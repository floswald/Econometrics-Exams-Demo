
# generate at least 1 TRUE answer out of nq questions

at_least_one <- function(nq){
    x = FALSE
    z = rep(FALSE,nq)
    while (!x){
        z = sample(c(TRUE,FALSE), size = nq, replace = TRUE)
        x = any(z)
    }
    stopifnot(any(z))
    z
}

check_at_least_one <- function(x){
    for (ie in 1:length(x)){
        for (iq in 1:length(x[[ie]])){
            if (sum(x[[ie]][[iq]]$metainfo$solution) == 0){
                print(paste("question",iq,"of exam number",ie,"has no correct answer"))
            }
        }
    }
}

