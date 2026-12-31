# Read the published list of model outputs with base R. Export only the top
# control-expressed genes, with explicit identities for every output vector.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
archive <- readRDS(args[1])
directory <- args[2]
canonical <- function(p) {
    labels <- setdiff(strsplit(p, "[_+]")[[1]], c("ctrl", ""))
    if (length(labels) == 0L) return("ctrl")
    paste(sort(labels, method = "radix"), collapse = "+")
}
get_seed <- function(seed) {
    tag <- paste0("norman_from_scfoundation-", seed, "-")
    models <- Filter(function(x) startsWith(x$name, tag), archive)
    if (!length(models)) return(invisible(NULL))
    names(models) <- vapply(models, function(x) substring(x$name, nchar(tag)+1L), "")
    stopifnot(!anyDuplicated(names(models)))
    truth <- models[["ground_truth"]]
    reference <- truth$prediction[[which(vapply(truth$perturbation, canonical, "") == "ctrl")]]
    # The source notebook ranks ties in original file order.
    genes <- names(reference)[order(-reference, seq_along(reference))[1:5000]]
    stopifnot(!anyNA(genes), !anyDuplicated(genes))
    writeLines(genes, file.path(directory, paste0("genes",seed,".txt")))
    for (model in setdiff(names(models), "uce33")) {
        stopifnot(grepl("^[a-z_]+$", model))
        rec <- models[[model]]
        labels <- vapply(rec$perturbation, canonical, "")
        stopifnot(!anyDuplicated(labels), length(rec$prediction) == length(labels))
        mat <- vapply(rec$prediction, function(v) unname(v[genes]), numeric(5000L))
        stopifnot(all(is.finite(mat)))
        stem <- file.path(directory, paste(seed, model, sep="-"))
        writeLines(labels, paste0(stem, ".txt"))
        writeBin(as.double(mat), paste0(stem, ".bin"), size=8L, endian="little")
    }
    cat("Exported seed", seed, "\n")
}
for (seed in 1:5) get_seed(seed)
# Check the archived split identifiers independently of the workbook.
params <- readRDS(args[3])
for (seed in 1:5) {
    group <- Filter(function(x) startsWith(x$name, paste0("norman_from_scfoundation-",seed,"-")), params)
    splits <- lapply(group, function(x) lapply(x$test_train_labels, function(z)
        sort(unname(vapply(z, canonical, "")))))
    for (s in splits) stopifnot(identical(s, splits[[1]]))
    for (split in c("train","val","test"))
        writeLines(splits[[1]][[split]], file.path(directory, paste0("split-",seed,"-",split,".txt")))
}
