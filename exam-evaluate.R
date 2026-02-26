# this script evaluates an exam after it has been conducted in class.
# full tutorial: https://www.r-exams.org/tutorials/exams2nops/
# We are at step 5 of this now: https://www.r-exams.org/intro/written/

# 1. Create exam (`exam-functions.R`)
# 2. Print pdfs
# 3. Conduct exam in class
# 4. Scan answer sheets 
# 5. evaluate: this script

# printer tips.
# Our printers work great for this. in the printer settings select "staple", "2-sided printing".
# Do NOT select any scaling options, i.e. print the page exactly as it is.
# Print everything with the exact same settings (careful if you use 2 different printers).

## load packages
library("exams")
library(tibble)
library(dplyr)
library(tinyplot)
library(reshape2)
library(openxlsx)
library(readxl)
library(stringr)

# set this
exams_dir = "2026-02-02"

# read the scanned pdfs
# you need to fix some faulty scans the first time round
# as soon as all the scans have been read correctly, the state is preserved and
# you don't have to run those lines again.
# nops_scan(dir = file.path(exams_dir,"scanned"),rotate = TRUE)
# nops_fix(Sys.glob(file.path(exams_dir,"scanned","nops_scan_*.zip")))
# nops_fix(Sys.glob(file.path(exams_dir,"scanned","nops_scan_*.zip")),exam = 11, display = "interactive")


# get a class register
# this is downloaded from esse3, i.e. the list of all students registered for this exam.
# You should make sure to never write into this file student-list.xls, in order to 
# preserve the initial state from the esse3 system.
reg_in = readxl::read_excel(file.path(exams_dir,"student-list.xls"),range = "C21:E300") %>%
    mutate(
        name = paste(Cognome,Nome),
        id = janitor::make_clean_names(name),
        registration = stringr::str_pad(Matricola, width = 7, pad = "0"), # left pad by default
    ) %>%
    select(registration,name,id) %>%
    filter(!is.na(registration)) %>%
    write.table(file = file.path(exams_dir,"reg_in.csv"), sep = ";", quote = FALSE, row.names = FALSE)
    
# evaluate the scanned exams
ev1 <- nops_eval(
    register = file.path(exams_dir,"reg_in.csv"),
    solutions = file.path(exams_dir, "pdf-exams",paste0("metrics-",exams_dir,".rds")),
    scans = Sys.glob(file.path(exams_dir,"scanned","nops_scan_*.zip")),
    # how to score partially correct answers? 
    # there are 5 rules. check out ?exams_eval to know more
    eval = exams_eval(partial = TRUE, negative = FALSE, rule = "false"),
    interactive = TRUE,
    dir = file.path(exams_dir, "evaluations")  # output HTMLs into
)
# hint: you can publish the zip folder in file.path(exams_dir, "evaluations") as is
# to moodle.

perc_failed = mean(ev1$points < 18)    

# report percent of correct answers
sols = readRDS(file.path(exams_dir, "pdf-exams",paste0("metrics-",exams_dir,".rds")))
points_to_score = data.frame(points_to_score = unlist(lapply(sols[[1]], function(x){ x$metainfo$points})))
points_to_score$question = paste0("points.",1:nrow(points_to_score))

# reshape data
me = melt(ev1 %>% select(registration,exam,starts_with("points.")), 
          id.vars = c("registration","exam"), variable.name = "question") %>%
    inner_join(points_to_score, by = "question") %>%
    mutate(question = as.numeric(unlist(lapply(strsplit(question, "\\."), function(x) x[[2]]))))

pdf(file.path(exams_dir,paste0("outcome-questions-",exams_dir,".pdf")),width = 10,height = 5)
me %>%
    group_by(exam, question) %>%
    summarise(perc_of_full_score = mean(value / points_to_score)) %>%
    plt(perc_of_full_score ~ question | exam, type= "bar", data = ., beside = TRUE, main = paste(round(perc_failed,2)*100, "% failed"))
dev.off()


# save the grade distribution
pdf(file.path(exams_dir,paste0("outcome-",exams_dir,".pdf")),width = 7,height = 5)
plt(~ points, type = "density", data = ev1,main = paste(round(perc_failed,2)*100, "% failed"))
plt_add(type = "vline", v = 18, col = "red")
dev.off()

# exam evaluation done
#=====================


# importing grades into esse3 system
# ==================================

# currently a bit painful because the system uses `.xls` format - a legacy format for excel
# dating to before Excel2007. The problem? It's a closed standard,
# so no other software than Excel can write it. Really painful, because in our context
# that means we have to copy and paste stuff around. 
# Below an approach that tries to minimize errors in merging resuls onto the esse3 list
# and taking great care not to reorder rows, such that the order of students stays fixed.
# I recommend to make a copy of "student-list.xls", maybe "student-list-upload.xls". You only
# *read* from "student-list.xls".


# write grades into excel at correct position
# register_orig = readxl::read_excel(file.path(exams_dir,"student-list.xls"))
register = readxl::read_excel(file.path(exams_dir,"student-list.xls"),range = "C21:S1000") %>%
    mutate(Matricola = str_pad(Matricola,7, pad = "0")) %>%
    left_join(ev1 %>%
                  select(registration, points),
              by = join_by(Matricola == registration)
                ) %>%
    filter(!is.na(Matricola))  # read until row 1000 to be sure to get all. here throw away empty rows

register = select(register, -`...6`)  # get rid of a weird column

register$Esito = round(register$points)

# fix dist
register = register %>%
    mutate(
        Esito = if_else(Esito < 18, 0, Esito),
        Esito = if_else(Esito > 30, 31, Esito)
    ) %>%
    mutate(Esito = as.character(Esito)) %>%
    mutate(Esito = if_else(is.na(Esito), "ASS", Esito))

print(paste(round(perc_failed,2)*100, "% failed.",100* round(mean(register$Esito == "ASS"),2),"% absent"))


# write into new xlsx workbook
wb <- createWorkbook()
addWorksheet(wb, "mygrades")
writeData(wb, "mygrades", register)

saveWorkbook(wb, file.path(exams_dir,"student-list-temp.xlsx"), overwrite = TRUE)

# now you manually open "student-list-upload.xls", and copy column `Esito` from
# "student-list-temp.xlsx" into "student-list-upload.xls"

print("DONE.")



