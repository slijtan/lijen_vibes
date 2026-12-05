# ============ Other projects served under a path of lijenvibes.fun ============
# Each project keeps its own CloudFront site (its own repo and deploy); this one just forwards
# lijenvibes.fun/<path>/... to it with the prefix removed.
#   /swing/...  ->  Swing Compare (repo golf-swing)

variable "path_projects" {
  description = "path prefix -> that project's CloudFront domain"
  type        = map(string)
  default = {
    swing = "d3h6bv4o2dj4av.cloudfront.net"
  }
}

data "aws_cloudfront_cache_policy" "disabled" {
  name = "Managed-CachingDisabled" # the project's own CloudFront does the caching
}

data "aws_cloudfront_origin_request_policy" "all_but_host" {
  name = "Managed-AllViewerExceptHostHeader" # its CloudFront only answers to its own host name
}

# /swing -> /swing/ (so relative links resolve), then /swing/x -> /x for the project's site
resource "aws_cloudfront_function" "strip_prefix" {
  name    = "${local.name_prefix}-strip-project-prefix"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = <<-JS
    function handler(event) {
      var r = event.request, m = r.uri.match(/^\/([^\/]+)(\/.*)?$/);
      if (!m[2]) {
        var qs = Object.keys(r.querystring).map(function (k) { return k + '=' + r.querystring[k].value; }).join('&');
        return { statusCode: 301, statusDescription: 'Moved', headers: { location: { value: '/' + m[1] + '/' + (qs ? '?' + qs : '') } } };
      }
      r.uri = m[2];
      return r;
    }
  JS
}
