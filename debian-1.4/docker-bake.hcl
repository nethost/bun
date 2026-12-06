variable "BUN_VERSION" {
  default = "1.4.5"
}

variable "REPOSITORIES" {
  default = [
    "docker.io/nethost/bun",
    "ghcr.io/nethost/bun",
    "quay.io/nethost/bun",
    "registry.cn-shanghai.aliyuncs.com/nethost/bun",
  ]
}

target "default" {
  context    = "."
  dockerfile = "Dockerfile"
  target     = "runtime"
  platforms  = ["linux/amd64", "linux/arm64"]
  args       = { BUN_VERSION = BUN_VERSION }
  tags = flatten([for repo in REPOSITORIES : [
    "${repo}:${BUN_VERSION}",
    "${repo}:${regex("^[0-9]+[.][0-9]+", BUN_VERSION)}",
    "${repo}:${regex("^[0-9]+[.][0-9]+", BUN_VERSION)}-slim",
  ]])
}
