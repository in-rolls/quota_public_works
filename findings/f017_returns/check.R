source("findings/f016_reservation_sources/check.R")
out <- "findings/f017_returns/results"
src <- read.table("findings/f017_returns/sources.sha256",col.names=c("hash","pdf"))
cache <- Sys.getenv("UP_RETURNS","data/derived/returns")
dir.create(cache,recursive=TRUE,showWarnings=FALSE)
for (i in seq_len(nrow(src))) {
  name <- src$pdf[i]
  subdir <- if (name=="g_pradhan.pdf") "2005/" else "2010/pradhan/"
  url <- paste0("https://raw.githubusercontent.com/in-rolls/local_elections_up/",
                "15618681f8498482549af87a048b97e24b7d8f2b/data/raw/",subdir,name)
  path <- file.path(cache,name)
  if (!file.exists(path)) {
    tmp <- paste0(path,".part")
    stopifnot(system2("curl",c("-qfsSL","--retry","3","-o",shQuote(tmp),url))==0,
              digest::digest(file=tmp,algo="sha256")==src$hash[i],file.rename(tmp,path))
  }
  stopifnot(digest::digest(file=path,algo="sha256")==src$hash[i])
}
ids <- arrow::read_parquet(file,col_select=c("key_2010","page_2005","sr_no_2005","gp_code_2005",
       "page_2010","sr_no_2010","gp_code_2010","original_filename_2010","district_code_2005"))
d <- inner_join(same,ids,by="key_2010",relationship="one-to-one")
targets <- bind_rows(
  transmute(d,gp,district,year=2005,pdf="g_pradhan.pdf",page=page_2005,
            serial=as.integer(sr_no_2005),local=as.integer(gp_code_2005),dunning=prior,returns=prior_alt),
  transmute(d,gp,district,year=2010,pdf=original_filename_2010,page=page_2010+1,
            serial=as.integer(sr_no_2010),local=as.integer(gp_code_2010),dunning=r,returns=r_alt))
stopifnot(!anyDuplicated(targets[c("pdf","page","serial","local")]))
read_pages <- function(z) {
  old <- z$year[1]==2005
  lo <- min(z$page)
  tmp <- tempfile(fileext=".html")
  on.exit(unlink(tmp))
  stopifnot(system2("pdftotext",c("-bbox","-f",lo,"-l",max(z$page),
            shQuote(file.path(cache,z$pdf[1])),shQuote(tmp)))==0)
  pages <- xml2::xml_find_all(xml2::read_html(tmp),"//page")
  bind_rows(lapply(unique(z$page),function(j) {
    w <- xml2::xml_find_all(pages[[j-lo+1]],".//word")
    x <- as.numeric(xml2::xml_attr(w,"xmin"))
    y <- as.numeric(xml2::xml_attr(w,"ymin"))
    text <- xml2::xml_text(w)
    right <- as.numeric(xml2::xml_attr(w,"xmax"))
    column <- if(old) x>=185 & x<280 else x>=159 & x<259
    council <- if(old) x>=113 & x<185 else x>=85 & x<159
    code <- if(old) right>90 & right<95 else right>74 & right<78
    idx <- which(right>54 & right<63 & grepl("^[0-9]+$",text))
    bind_rows(lapply(idx,function(k) {
      line <- abs(y-y[k])<4
      cell <- function(col) paste0(text[line & col][order(x[line & col])],collapse="")
      tibble(pdf=z$pdf[1],page=j,printed=as.integer(text[k]),
        number=suppressWarnings(as.integer(cell(code))),name=cell(council),token=cell(column))
    }))
  }))
}
pages <- bind_rows(lapply(split(targets,targets$district),function(v)
  bind_rows(lapply(split(v,v$year),read_pages))))
saveRDS(pages,"data/derived/printed.rds")
source("findings/f017_returns/verify.R")
