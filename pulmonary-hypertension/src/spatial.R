# Read stored slots only. No Seurat installation or mutation of the object.
suppressPackageStartupMessages(library(Matrix))
x=readRDS(Sys.glob("cache/geo/GSE345643*corrected*rds"))
m=attr(x,"meta.data")
a=attr(x,'assays')[[1]]
counts=attr(a,'layers')$counts
genes=attr(attr(a,'features'),'dimnames')[[1]]
ids=attr(attr(a,'cells'),'dimnames')[[1]]
stopifnot(identical(ids,rownames(m)),nrow(counts)==length(genes),ncol(counts)==nrow(m),!anyDuplicated(genes))
rownames(counts)=genes
targets=c("YAP1","WWTR1","LOX","LOXL2","COL1A1","CCN2","CTGF","CCN1","CYR61","DCN","LUM","PDGFRA","TNNT2","MYH6","MYH7","PECAM1","VWF","CDH5","PPARGC1A","CPT1B","ACADM","PDK4","CD36","NPPA","NPPB","POSTN","COL3A1","FAP","ACTA2","CX3CR1","SPP1","VCAN","CD68","TREM2","HMOX1","BMPR2","ACVRL1","ENG","ID1","ID2","ID3","KLF2","SLC2A1","SLC2A4")
sel=intersect(targets,genes)
print(dim(counts));print(sel);print(table(m$group, m$patient));print(table(m$cell_type_rctd_doublet))
writeLines(genes,'results/spatial_genes.txt')
out=data.frame(m[,c("patient","group","x_centroid","y_centroid","cell_area","cell_type_seurat","cell_type_rctd_doublet")],lib=Matrix::colSums(counts),t(as.matrix(counts[sel,,drop=FALSE])))
write.csv(out,gzfile('cache/geo/spatial_compact.csv.gz'),row.names=FALSE)
