variable "BUN_VERSION" {
  default = "1.5.0"
}

variable "REPOSITORIES" {
  default = [
    "docker.io/nethost/bun",
    "ghcr.io/nethost/bun",
    "quay.io/nethost/bun",
    "registry.cn-shanghai.aliyuncs.com/nethost/bun",
  ]
}

group "default" {
  targets = ["slim", "base"]
}

target "common" {
  context    = "."
  dockerfile = "Dockerfile"
  platforms  = ["linux/amd64", "linux/arm64"]
  args       = { BUN_VERSION = BUN_VERSION }
  # The Aliyun registry rejects attestation manifests in an image index.
  attest = [
    "type=provenance,disabled=true",
    "type=sbom,disabled=true",
  ]
}

target "slim" {
  inherits = ["common"]
  target   = "slim"
  tags = [for repo in REPOSITORIES :
    "${repo}:${regex("^[0-9]+[.][0-9]+", BUN_VERSION)}-slim"
  ]
}

target "base" {
  inherits = ["common"]
  target   = "base"
  tags = flatten([for repo in REPOSITORIES : [
    "${repo}:${regex("^[0-9]+[.][0-9]+", BUN_VERSION)}",
    "${repo}:${regex("^[0-9]+[.][0-9]+", BUN_VERSION)}-base",
  ]])
}
