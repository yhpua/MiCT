publish_tutorial <- function(source_html, slug=tools::file_path_sans_ext(basename(source_html)), docs_dir="docs", section="tutorials") {
 stopifnot(file.exists(source_html))
 if(!requireNamespace("xml2",quietly=TRUE)||!requireNamespace("rvest",quietly=TRUE)) stop("Run install.packages(c('xml2','rvest'))")
 home=file.path(docs_dir,"index.html"); if(!file.exists(home)) stop("Build pkgdown first; missing ",home)
 outdir=file.path(docs_dir,section); dir.create(outdir,recursive=TRUE,showWarnings=FALSE)
 pkg=xml2::read_html(home); tut=xml2::read_html(source_html)
 nav=rvest::html_element(pkg,"nav.navbar"); if(is.na(nav)) stop("pkgdown navbar not found")
 old=rvest::html_elements(tut,"nav#mict-package-nav, nav[data-mict-pkgdown-nav='true']"); if(length(old)) xml2::xml_remove(old)
 nc=xml2::read_html(as.character(nav)) |> rvest::html_element("nav"); xml2::xml_set_attr(nc,"data-mict-pkgdown-nav","true")
 # Point Tutorials to the published standalone page.
 for(a in rvest::html_elements(nc,"a[href='tutorials/index.html']")) xml2::xml_set_attr(a,"href","tutorials/Getting_Started_with_MiCT.html")
 for(n in rvest::html_elements(nc,"*")) for(a in c("href","src","action","data-search-index")){
   v=xml2::xml_attr(n,a); if(is.na(v)||v==""||grepl("^(https?:|mailto:|tel:|#|data:|javascript:)",v)) next
   xml2::xml_set_attr(n,a,paste0("../",sub("^\\./","",v)))
 }
 deps=rvest::html_elements(pkg,"head link[rel='stylesheet'], head script[src]"); hd=rvest::html_element(tut,"head")
 # Quarto already has Bootstrap: never import pkgdown Bootstrap a second time.
 deps=deps[!grepl("bootstrap-5\\.3\\.1|headroom|bootstrap-toc|clipboard\\.js", vapply(deps, function(n) paste0(xml2::xml_attr(n,"href")," ",xml2::xml_attr(n,"src")), character(1)))]
 for(n in deps){
   cl=xml2::read_html(as.character(n)) |> rvest::html_element("link, script")
   for(a in c("href","src")){v=xml2::xml_attr(cl,a);if(!is.na(v)&&v!=""&&!grepl("^(https?:|//|data:)",v)) xml2::xml_set_attr(cl,a,paste0("../",sub("^\\./","",v)))}
   xml2::xml_add_child(hd,cl)
 }
 st=xml2::read_xml('<style id="mict-pkgdown-integration">body{padding-top:70px!important}nav[data-mict-pkgdown-nav="true"]{width:100%!important;left:0!important;right:0!important}</style>')
 xml2::xml_add_child(hd,st)
 # Keep navbar-specific corrections separate from Quarto's scientific styling.
 link <- xml2::read_xml('<link rel="stylesheet" href="mict-navbar-fix.css" id="mict-navbar-fix"/>')
 xml2::xml_add_child(hd, link)
 body=rvest::html_element(tut,"body"); first=xml2::xml_child(body,1)
 if(!is.na(first)) xml2::xml_add_sibling(first,nc,.where="before") else xml2::xml_add_child(body,nc)
 outfile=file.path(outdir,paste0(slug,".html")); xml2::write_html(tut,outfile,options="format")
 message("Published: ",normalizePath(outfile,winslash="/",mustWork=FALSE)); invisible(outfile)
}