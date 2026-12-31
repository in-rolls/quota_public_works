root <- Sys.getenv("QUOTA_SPENDING", "data/external/quota_spending")
files <- read.csv("upstream/rde_2018/manifest.csv")
files <- files[startsWith(files$path, "data/"), ]
stopifnot(nrow(files) == 14L, !anyDuplicated(files$path))
valid <- function(path, i) {
  file.exists(path) && file.size(path) == files$bytes[i] &&
    digest::digest(path, file = TRUE, algo = "sha256") == files$sha256[i]
}
for (i in seq_len(nrow(files))) {
  path <- file.path(root, files$path[i])
  if (!file.exists(path) && !nzchar(Sys.getenv("QUOTA_SPENDING"))) {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    tmp <- paste0(path, ".part")
    status <- system2("curl", c("-qfsSL", "--retry", "3", "-o", shQuote(tmp), shQuote(files$source[i])))
    stopifnot(status == 0, valid(tmp, i), file.rename(tmp, path))
  }
  if (!valid(path, i)) stop("Missing or changed input: ", path)
}
message("Verified ", nrow(files), " pinned inputs")
