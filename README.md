# Econometrics Exam Management System @ ESOMAS Turin - DEMO

This repository contains an automated system for creating, conducting, and evaluating paper-based multiple-choice exams using the [R-exams](https://www.r-exams.org/) package. The system generates randomized exam versions with NOPS (Numerical Optical Pattern Scoring) format, allowing for automated scanning and evaluation.

> This is a demo version which includes only 2 actual questions for demonstration purposes.

## Overview

The workflow supports:
- **Automated exam generation** with randomized questions from a question bank
- **Multiple exam versions** to prevent cheating
- **PDF and HTML output** for testing and printing
- **Automated scanning** of answer sheets
- **Partial credit scoring** with configurable rules
- **Grade reports and analytics** with visual outputs

## R-exams Package Resources

This project is built on the R-exams package. For comprehensive documentation, visit:

- **Official Website**: [https://www.r-exams.org/](https://www.r-exams.org/)
- **Written Exams Tutorial**: [https://www.r-exams.org/intro/written/](https://www.r-exams.org/intro/written/)
- **NOPS Tutorial**: [https://www.r-exams.org/tutorials/exams2nops/](https://www.r-exams.org/tutorials/exams2nops/)
- **Package Documentation**: Available on [CRAN](https://cran.r-project.org/package=exams)

## Project Structure

The repository is organized by exam dates, with each exam session in its own directory:

```
Econometrics-Exams/
├── exam-create.R           # Script to generate exams
├── exam-evaluate.R         # Script to evaluate scanned exams
├── exam-functions.R        # Helper functions
└── YYYY-MM-DD/             # Exam session directory (e.g., 2026-02-02)
    ├── questions/          # Question bank (.Rmd files)
    ├── pdf-exams/          # Generated PDF exams
    ├── html-exams/         # Test HTML versions (no solutions)
    ├── html-exams-solutions/ # Test HTML versions (with solutions) - empty here
    ├── scanned/            # Scanned answer sheets
    ├── evaluations/        # Individual student results (HTML reports)
    └── student-list.xls    # Class register from esse3 system
```

## Step-by-Step Workflow

### Step 1: Create Question Bank

Create individual question files in `.Rmd` format following the [R-exams question format](https://www.r-exams.org/intro/dynamic/). Each question file should contain:
- Question text with optional randomization
- Answer choices
- Solution metadata
- Explanation (optional)

Store all question files in the `YYYY-MM-DD/questions/` directory.

### Step 2: Configure Exam Creation

Open `exam-create.R` and configure:

1. **Set the exam date**:
   ```r
   exams_dir = "2026-02-02"  # Change to your exam date
   ```

2. **Define your question list**:
   ```r
   qs = tribble(
       ~number, ~file, ~points,
       1, "question1.Rmd", 2,
       2, "question2.Rmd", 3,
       # ... add all questions
   )
   ```

3. **Set exam parameters**:
   ```r
   nversions = 3  # Number of different exam versions
   ```

4. **Verify total points**:
   ```r
   stopifnot(sum(qs$points) == 34)  # Adjust to your target
   ```

### Step 3: Generate HTML Test Versions

Run the HTML generation section to create test versions for review:
```r
exams2html(file = question_paths, ...)
```

Open the generated HTML files in your browser to verify:
- Question formatting
- LaTeX rendering
- Image quality
- Answer options

### Step 4: Generate PDF Exams

Once satisfied with the HTML versions, generate the printable PDF exams:

```r
exams2nops(file = question_paths, n = nversions, ...)
```

This creates:
- Individual PDF files for each exam version
- An `.rds` file containing the solutions

**Important**: The script automatically checks that each question has at least one correct answer using the `check_at_least_one()` function.

### Step 5: Print and Conduct Exam

**Printing Tips**:
- Use printer settings: "staple" + "2-sided printing"
- **NO scaling options** - print pages exactly as they are
- Use identical settings for all copies (especially if using multiple printers)
- The NOPS format requires precise positioning for scanning

**Before the exam**, ensure students understand:
- How to mark their registration ID (7 digits, pad with 0 if needed)
- Multiple correct answers are possible per question
- Partial credit scoring rules

### Step 6: Scan Answer Sheets

After the exam, scan all answer sheets to PDF format and place them in the `YYYY-MM-DD/scanned/` directory.

Use the NOPS scanning function:
```r
nops_scan(dir = file.path(exams_dir, "scanned"), rotate = TRUE)
```

If there are scanning errors, use the interactive fixing tool:
```r
nops_fix(Sys.glob(file.path(exams_dir, "scanned", "nops_scan_*.zip")))
```

### Step 7: Prepare Class Register

Download the class register from the esse3 system and save it as `student-list.xls` in the exam directory. The script will:
- Read the register
- Format student IDs (7 digits with left padding)
- Create clean student names
- Generate `reg_in.csv` for the evaluation process

### Step 8: Evaluate Exams

Open `exam-evaluate.R` and:

1. **Set the exam date**:
   ```r
   exams_dir = "2026-02-02"
   ```

2. **Run the evaluation**:
   ```r
   ev1 <- nops_eval(
       register = file.path(exams_dir, "reg_in.csv"),
       solutions = file.path(exams_dir, "pdf-exams", ...),
       scans = Sys.glob(file.path(exams_dir, "scanned", "nops_scan_*.zip")),
       eval = exams_eval(partial = TRUE, negative = FALSE, rule = "false"),
       interactive = TRUE,
       ...
   )
   ```

This generates:
- Individual HTML reports for each student (in `evaluations/`)
- A ZIP file ready for upload to Moodle
- Grade statistics and visualizations

### Step 9: Analyze Results

The script automatically generates:

1. **Question-level performance** (`outcome-questions-YYYY-MM-DD.pdf`):
   - Percentage of full score per question
   - Comparison across exam versions

2. **Overall grade distribution** (`outcome-YYYY-MM-DD.pdf`):
   - Density plot of scores
   - Failure rate

### Step 10: Import Grades to esse3

The script prepares grades for import:

1. Generates `student-list-temp.xlsx` with computed grades
2. Converts scores to esse3 format:
   - Scores < 18: 0 (failed)
   - Scores > 30: 31 ("30 e lode")
   - Absent students: "ASS"

3. **Manual step**: Copy the `Esito` column from `student-list-temp.xlsx` to your esse3 upload file

## File Descriptions

### `exam-create.R`

Main script for exam generation. Key features:
- Creates directory structure for new exams
- Defines question list with points allocation
- Generates reproducible exams using date-based seeds
- Produces both HTML (testing) and PDF (printing) versions
- Includes custom LaTeX headers for advanced formatting
- Verifies exam integrity (at least one correct answer per question)

### `exam-evaluate.R`

Main script for exam evaluation. Key features:
- Scans and processes answer sheets
- Matches students to their exams
- Computes scores with partial credit
- Generates individual feedback reports
- Creates statistical visualizations
- Prepares grades for esse3 import

### `exam-functions.R`

Helper functions:
- `at_least_one(nq)`: Ensures at least one TRUE value in answer arrays
- `check_at_least_one(x)`: Validates that every question has at least one correct answer

## Important Notes

### Registration ID Format
- Most UniTo student IDs are 7 digits
- If a student has a 6-digit ID, they must add a "0" at the beginning
- Example: `123456` → `0123456`

### Scoring Rules

The exam uses partial credit scoring with the following logic:

For a question with `n` correct answers, `m` incorrect answers, and total points `y`:
- Each correct answer marked: `+y/n` points
- Each incorrect answer marked: `-y/m` points (when `negative = TRUE`)
- Minimum score per question: 0

**Example**: Question worth 4 points, 2 correct options, 3 incorrect options:
- Mark 1 correct + 1 incorrect: `4(1/2 - 1/3) = 0.667` points

### LaTeX Dependencies

If your questions include complex formatting (regression tables, special packages), add the required LaTeX packages to the `latex_header` vector in `exam-create.R`. The current setup includes support for:
- `tabularray` - Advanced tables
- `modelsummary` - Regression table formatting
- `float`, `graphicx` - Images and floating objects

### Reproducibility

Exams are fully reproducible thanks to:
- Date-based seed offsets
- Fixed seed matrix for each question/version combination
- Stored `.rds` solution files

To regenerate an identical exam, simply rerun `exam-create.R` with the same date and question list.

## Requirements

### R Packages
```r
install.packages(c(
    "exams",
    "tibble",
    "dplyr",
    "tinyplot",
    "reshape2",
    "openxlsx",
    "readxl",
    "stringr",
    "janitor"
))
```

### LaTeX
A working LaTeX installation is required for PDF generation. Recommended:
- **macOS**: MacTeX
- **Windows**: MiKTeX
- **Linux**: TeX Live

## License

This project is for educational use in the context of UniTo - ESOMAS Econometrics course.

## Support

For issues with the R-exams package, consult:
- [R-exams Forum](https://www.r-exams.org/contact/)
- [Package Vignettes](https://cran.r-project.org/package=exams)

