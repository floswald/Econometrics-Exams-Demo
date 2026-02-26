# This script creates an exam.
# You need to change the `exams_dir` below to reflect the particular exam you want to create.

## load package
library(exams)
library(tibble)

# like here: I want to create an exam for 2nd of feb 2026
exams_dir = "2026-02-02"

# let's create a folder structure
dir.create(file.path(exams_dir,"questions"), recursive = TRUE) # will warn if already exists.
dir.create(file.path(exams_dir,"pdf-exams"), recursive = TRUE) 
dir.create(file.path(exams_dir,"scanned"), recursive = TRUE) 
dir.create(file.path(exams_dir,"html-exams"), recursive = TRUE) # we'll put test exams here
dir.create(file.path(exams_dir,"html-exams-solutions"), recursive = TRUE) # we'll put test exams here
dir.create(file.path(exams_dir,"evaluations"), recursive = TRUE) 


# List of questions to include in exam.
# I create a tibble with question number, file path, and points.
# it's important to keep the actual question files (in .Rmd format)
# together with each version of the exam inside in `exams_dir`

qs = tribble(
    ~number,~file, ~points,
    1,"dummy.Rmd",2,
    2,"reg-intercept.Rmd",1,
    3,"Exercise1ex.Rmd",1,
    4,"logprice.Rmd",1,
    5,"confint.Rmd",1,
    6,"covxe.Rmd",1,
    7,"meanresid.Rmd",1,
    8,"nonlinear.Rmd",3,
    9,"regression-interaction.Rmd",3,
    10,"regression.Rmd",2,
    11,"prop_samplemean.Rmd",1,
    12,"LS-assumptions.Rmd",2,
    13,"LS-assumptions2.Rmd",2,
    14,"OVB.Rmd",2,
    15,"coefplot.Rmd",1,
    16,"SDO.Rmd",2,
    17, "IV.Rmd",1,
    18, "DiDex3.Rmd",3,
    19, "BLUE.Rmd",2,
    20, "OLSex1.Rmd",2
)
nqs = nrow(qs)  # number of questions on exam
nversions = 3   # number of different versions of this exam
question_paths = file.path(exams_dir,"questions",qs$file) # file path to all questions

# seed setup: the exam is reproducible by using the date `exams_dir` as an offset for a seed
# (each question has a separate seed value)
seed_offset = as.numeric(as.Date(exams_dir)) * (nqs*nversions + 1)
seed_values = seed_offset:(seed_offset + nqs*nversions - 1)
    
# testing
# it makes sense to first compile this to the html version of the exam
# to check that everything looks as intended.
exams2html(file = question_paths,
           n = nversions,
           seed = matrix(seed_values,nversions,nqs, byrow = TRUE),
           dir = file.path(exams_dir,"html-exams")
        )
exams2html(file = question_paths,
           n = nversions,
           solution = TRUE,
           seed = matrix(seed_values,nversions,nqs, byrow = TRUE),
           dir = file.path(exams_dir,"html-exams-solutions")
)
# open file.path(exams_dir,"html-exams","plain1.html") in your browser to inspect.

# ok, great. Now we want to same thing as a pdf. 
# depending on what objects you have in the exam, you need to include more or
# less latex packages. Here I want to have regression tables generated 
# with the `modelsummary` package, which has a few extra latex dependencies.
# I'm adding each line of a possible latex preamble in a character vector. 
# Again, if you don't have any fancy stuff (plain latex only) then nothing to add.

latex_header = c("\\usepackage{tabularray}",
                 "\\usepackage{float}",
                 "\\usepackage{graphicx}",
                 "\\usepackage{codehigh}",
                 "\\usepackage[normalem]{ulem}",
                 "\\UseTblrLibrary{booktabs}",
                 "\\UseTblrLibrary{siunitx}",
                 "\\newcommand{\\tinytableTabularrayUnderline}[1]{\\underline{#1}}",
                 "\\newcommand{\\tinytableTabularrayStrikeout}[1]{\\sout{#1}}",
                 "\\NewTableCommand{\\tinytableDefineColor}[3]{\\definecolor{#1}{#2}{#3}}")

# this call will generate the pdf version of the exams
# notice the `intro` argument, where you can put any kind of additional exam info
exams2nops(file = question_paths,n = nversions,
           institution = "UniTo - ESOMAS: Econometrics SEM0103",
           date = exams_dir,logo = NULL,reglength = 7,
           dir = file.path(exams_dir,"pdf-exams"), name = paste0("metrics-",exams_dir),
           newpage = TRUE, # each question on a new page? Useful for keeping latex output close together (tables...)
           duplex = FALSE, # print duplex?
           showpoints = TRUE,
           seed = matrix(seed_values,nversions,nqs, byrow = TRUE),
           points = qs$points,  # assign points to each question
           blank = 0, # add so many blank pages in the end
           intro = paste("\\textbf{Important Information. Read Before you start!} 
           \\begin{enumerate}
           \\item Registration: Most UniTo student IDs are 7 digits long. If your student ID is \\emph{6 digits long}, add a `0` in the first position. So, if your ID is like `123456`, then you should mark `0123456`.
           \\item There are",nqs,
           "questions on this exam. Each question is contained
           on a separate page. Do not separate your answer sheet from the rest
           of the pages, and hand in everything together at the end of the exam.
           \\item The points carried by each question are clearly indicated. Each question has \\emph{at least one} correct answer, i.e. 
           there could be one or more boxes to tick. (If no answer is correct, you will find the option \\emph{none are correct} to tick.)
           \\textbf{The points do not indicate the number of correct answers!}
           \\item \\textbf{Multiple Choice Setup:} A question yields the indicated points only if it is answered completely correctly. 
           This means that \\emph{all} correct statements must be marked, and \\emph{no} incorrect statement must be marked. You get points for partially correct answers. If the question
           has $n$ correct and $m$ incorrect statements, you get the fraction $+ 1/n$ of the full score for each correct answer, and you get fraction $-1/m$ of the full score for each wrong answer.
           \\item For example: Suppose a question has $y = 4$ points, and there are 5 choices to make, $n=2$ correct, $m=3$ wrong. You mark 1 correct and one wrong option. You score $y (1/n - 1/m) = 4 (1/2 - 1/3) = 4 (0.166) = 0.667$ points
           on that question. This score trades off the fact that you missed one additional correct choice, but you selected a wrong option instead.
           You cannot score less than 0 on any given question.
           \\end{enumerate}
           Thanks, and Good Luck!"),
           header = latex_header)

# check: reads the generated solutions and checks that at least one option is correct in each question
source("exam-functions.R")
sols = readRDS(file.path(exams_dir,"pdf-exams",paste0("metrics-",exams_dir,".rds")))
check_at_least_one(sols)
stopifnot(sum(qs$points) == 34)  # how many total points do you want to give on the exam?

