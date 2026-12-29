# shiny-flyer
# functions

#' Create temp directory
#' @param session Shiny session object
#' @return Path to temporary directory
#'
fn_dir <- function(session) {
  wd <- file.path(tempdir(check = TRUE), session$token)
  if (!dir.exists(wd)) dir.create(wd)
  cat(paste0("Working directory: ", wd, "\n"))
  return(wd)
}

#' Get function version
#' @return Function version string
#'
fn_version <- function() {
  return("v1.1.0")
}

#' Largest size of an uploaded image in MB
image_limit <- 1

#' Detect the image type from the content of a file
#' @param path Path to a file
#' @return One of "png", "jpg", "gif", "svg" or NA
#'
fn_image_type <- function(path) {
  bytes <- readBin(path, "raw", file.size(path))
  starts_with <- function(x) length(bytes) >= length(x) && identical(bytes[seq_along(x)], as.raw(x))
  if (starts_with(c(0x89, 0x50, 0x4e, 0x47))) return("png")
  if (starts_with(c(0xff, 0xd8, 0xff))) return("jpg")
  if (starts_with(c(0x47, 0x49, 0x46, 0x38))) return("gif")
  # svg is text, the root element can come after a declaration and comments
  if (!any(bytes == 0) && grepl("<svg[[:space:]/>]", rawToChar(bytes), useBytes = TRUE)) return("svg")
  NA_character_
}

#' Validate image upload
#' @param x Uploaded image
#' @return NULL or a message
#'
fn_validate_im <- function(x) {
  if ((x$size / 1024 / 1024) > image_limit) {
    return(paste0("Image must not be larger than ", image_limit, " MB."))
  }
  if (is.na(fn_image_type(x$datapath))) return("Image must be a valid PNG, JPEG, GIF or SVG file.")
}

#' Handle image selection or upload and return metadata
#' @param option Either "Select" or "Upload".
#' @param selected_value Value from the picker when option == "Select".
#' @param choices Images that can be selected.
#' @param upload Shiny fileInput object when option == "Upload".
#' @param workdir Session working directory where files should be stored.
#' @param kind Short label used for filenames and messages (e.g. "background").
#' @return A list(path = <relative path>) or NULL.
#'
handle_image_asset <- function(option, selected_value, choices, upload, workdir, kind = "image") {
  if (identical(option, "Select")) {
    if (is.null(selected_value) || identical(selected_value, "")) return(NULL)
    if (!isTRUE(selected_value %in% choices)) shiny::validate(paste("The", kind, "is not in the list."))
    return(list(path = selected_value))
  }

  if (!is.data.frame(upload)) shiny::validate(paste("Please upload a", kind, "image."))
  shiny::validate(fn_validate_im(upload))
  dest <- file.path("upload", paste0(kind, ".", fn_image_type(upload$datapath)))
  dir.create(file.path(workdir, "upload"), showWarnings = FALSE)
  file.copy(upload$datapath, file.path(workdir, dest), overwrite = TRUE)
  list(path = dest)
}

#' Copy the files needed to render a flyer
#' @param path Output directory path
#'
copy_dirs <- function(path) {
  file.copy(c("_extensions", "fonts", "www", "preview.qmd"), path, recursive = TRUE)
}

# fonts ------------------------------------------------------------------------

# font that comes with the app
default_font <- "Lato"

# fonts on Google Fonts for writing systems and symbols that the default font does not have
script_fonts <- c(
  "Noto Sans Arabic" = "\\p{Arabic}",
  "Noto Sans Hebrew" = "\\p{Hebrew}",
  "Noto Sans Armenian" = "\\p{Armenian}",
  "Noto Sans Georgian" = "\\p{Georgian}",
  "Noto Sans Ethiopic" = "\\p{Ethiopic}",
  "Noto Sans Devanagari" = "\\p{Devanagari}",
  "Noto Sans Bengali" = "\\p{Bengali}",
  "Noto Sans Gurmukhi" = "\\p{Gurmukhi}",
  "Noto Sans Gujarati" = "\\p{Gujarati}",
  "Noto Sans Oriya" = "\\p{Oriya}",
  "Noto Sans Tamil" = "\\p{Tamil}",
  "Noto Sans Telugu" = "\\p{Telugu}",
  "Noto Sans Kannada" = "\\p{Kannada}",
  "Noto Sans Malayalam" = "\\p{Malayalam}",
  "Noto Sans Sinhala" = "\\p{Sinhala}",
  "Noto Sans Thai" = "\\p{Thai}",
  "Noto Sans Lao" = "\\p{Lao}",
  "Noto Sans Khmer" = "\\p{Khmer}",
  "Noto Sans Myanmar" = "\\p{Myanmar}",
  "Noto Serif Tibetan" = "\\p{Tibetan}",
  "Noto Sans JP" = "[\\p{Hiragana}\\p{Katakana}]",
  "Noto Sans KR" = "\\p{Hangul}",
  "Noto Sans SC" = "[\\p{Han}\\p{Bopomofo}\\x{3000}-\\x{303F}\\x{FF00}-\\x{FFEF}]",
  "Noto Emoji" = "[\\x{2600}-\\x{27BF}\\x{1F000}-\\x{1FAFF}]",
  "Noto Sans Symbols 2" = "(?![\\x{25A1}\\x{25AA}\\x{25AB}\\x{25CA}-\\x{25CF}\\x{25E6}])[\\x{2300}-\\x{23FF}\\x{25A0}-\\x{27BF}\\x{2B00}-\\x{2BFF}]",
  "Noto Sans Symbols" = "[\\x{2160}-\\x{2182}]",
  "Noto Sans Math" = "(?![\\x{2202}\\x{220F}\\x{2211}\\x{2212}\\x{2215}\\x{2219}\\x{221A}\\x{221E}\\x{222B}\\x{2248}\\x{2260}\\x{2261}\\x{2264}\\x{2265}])[\\x{219A}-\\x{22FF}\\x{27C0}-\\x{2AFF}\\x{1D400}-\\x{1D7FF}]"
)

#' Lines of a text that have other characters than ASCII
#' @param x Text, or a list of texts
fn_special_lines <- function(x) {
  x <- enc2utf8(as.character(unlist(x)))
  x <- unlist(strsplit(x[!is.na(x) & validUTF8(x)], "\n", fixed = TRUE))
  x[grepl("[^\\x01-\\x7F]", x, perl = TRUE)]
}

#' Fonts for the writing systems and symbols in a text
#' @details The text is only checked here and is not sent to Google Fonts.
#' @param x Text, or a list of texts
#' @return Names of fonts on Google Fonts, empty if the default font is enough
fn_script_fonts <- function(x) {
  x <- fn_special_lines(x)
  if (length(x) == 0) return(character())
  found <- vapply(script_fonts, function(pattern) grepl(pattern, x, perl = TRUE), logical(length(x)))
  found <- matrix(found, nrow = length(x), dimnames = list(NULL, names(script_fonts)))
  # the fonts for Japanese and Korean also have the Chinese characters used in those languages
  found[, "Noto Sans SC"] <- found[, "Noto Sans SC"] & !found[, "Noto Sans JP"] & !found[, "Noto Sans KR"]
  names(script_fonts)[colSums(found) > 0]
}

#' Letters in a text that none of the fonts have
#' @param x Text, or a list of texts
#' @return The letters as one string, or NULL
fn_unknown_letters <- function(x) {
  letters <- unique(unlist(strsplit(fn_special_lines(x), "")))
  # ASCII is in every font
  letters <- letters[grepl("[^\\x01-\\x7F]", letters, perl = TRUE)]
  known <- c("[\\p{Latin}\\p{Greek}\\p{Cyrillic}\\p{Common}\\p{Inherited}]", script_fonts)
  for (pattern in known) {
    if (length(letters) == 0) return(NULL)
    letters <- letters[!grepl(pattern, letters, perl = TRUE)]
  }
  if (length(letters) > 0) paste(utils::head(letters, 20), collapse = " ")
}

#' Folder of a downloaded font
#' @param wd Session working directory
#' @param font Name of the font
#'
fn_font_dir <- function(wd, font) {
  file.path(wd, "fonts", "google", gsub(" ", "-", font))
}

#' Download the font files of a font from Google Fonts
#' @param font Name of the font on Google Fonts
#' @param dir Folder where the files are saved. It is only created when all files are downloaded.
#'
fn_download_font <- function(font, dir) {
  options(timeout = 120)
  part <- paste0(dir, "-part")
  unlink(part, recursive = TRUE)
  dir.create(part, recursive = TRUE)
  download <- function(url, path) {
    utils::download.file(url, path, method = "libcurl", mode = "wb", quiet = TRUE)
    if (!file.exists(path) || file.size(path) == 0) stop("Download failed.")
  }

  css <- file.path(part, "font.css")
  download(paste0(
    "https://fonts.googleapis.com/css2?family=", gsub(" ", "+", font, fixed = TRUE),
    ":ital,wght@0,400;0,600;0,700;1,400;1,700"
  ), css)
  lines <- readLines(css, warn = FALSE)
  urls <- unique(unlist(regmatches(lines, gregexpr("https://fonts\\.gstatic\\.com/[^)]+\\.(ttf|otf)", lines))))
  if (length(urls) == 0) stop("There are no usable font files.")
  for (i in seq_along(urls)) {
    download(urls[i], file.path(part, paste0("font-", i, ".", tools::file_ext(urls[i]))))
  }
  if (!file.rename(part, dir)) stop("The font could not be saved.")
}

#' Check if the font of a render was not found, as reported by the extension
#' @param wd Session working directory
#'
fn_font_missing <- function(wd) {
  log <- file.path(wd, "preview.log")
  x <- if (file.exists(log)) readLines(log, warn = FALSE, encoding = "UTF-8") else character()
  any(grepl("font not found: ", x, fixed = TRUE))
}

# render -----------------------------------------------------------------------

# number of renders that run at the same time, others wait
render_limit <- 4
render_state <- new.env()
render_state$running <- 0

#' Environment variables for Quarto
#' @param ... Named values that are added
#' @details Text from users can print environment variables, so only those that Quarto needs are
#' passed on.
#' @return A named character vector
#'
fn_env <- function(...) {
  x <- Sys.getenv()
  x <- setNames(as.character(x), names(x))
  needed <- grepl("^(PATH|HOME|USER|LANG|LANGUAGE|LC_.*|TZ|TMPDIR|SSL_CERT_(FILE|DIR)|LD_LIBRARY_PATH|CONDA_PREFIX|QUARTO_.*|DENO_.*|TYPST_.*|XDG_.*)$", names(x))
  secret <- grepl("TOKEN|KEY|SECRET|PASS|AUTH", names(x))
  x <- x[needed & !secret]
  added <- c(...)
  c(x[!names(x) %in% names(added)], added)
}

#' Count the pages of a PDF made by Typst
#' @param path Path to the PDF
#'
fn_page_count <- function(path) {
  length(grepRaw("/Type ?/Page[^A-Za-z]", readBin(path, "raw", file.size(path)), all = TRUE))
}

#' Delete the directory of a session
#' @details A process that was just stopped can still write a file, so the directory is deleted again later.
#' @param dir Path to the directory
fn_remove_dir <- function(dir) {
  unlink(dir, recursive = TRUE)
  for (delay in c(1, 5)) later::later(function() unlink(dir, recursive = TRUE), delay)
  invisible()
}

#' Delete a directory once this R process is gone
#'
#' R does not run any code when it is killed or when its terminal is closed. A small background
#' process waits for R to exit and then deletes the directory. It ignores the signals that stop R.
#' @param dir Path to the directory, normally the temporary directory of this R process
fn_clean_after_exit <- function(dir) {
  if (.Platform$OS.type != "unix") return(invisible())
  script <- "trap '' HUP INT TERM; while kill -0 \"$1\" 2>/dev/null; do sleep 2; done; rm -rf -- \"$2\""
  system2(
    "sh", c("-c", shQuote(script), "sh", Sys.getpid(), shQuote(normalizePath(dir))),
    wait = FALSE, stdout = FALSE, stderr = FALSE
  )
  invisible()
}

#' Render the flyer in a separate process
#' @param wd Session working directory
#' @param metadata List of metadata for the template
#' @param layout One of the formats in layouts
#' @param job Environment used by fn_render_stop
#' @param timeout Longest time in seconds
#' @return A promise with the path to the PDF
#'
fn_render <- function(wd, metadata, layout = layouts[[1]], job = new.env(), timeout = 180) {
  pdf <- file.path(wd, "preview.pdf")
  log <- file.path(wd, "preview.log")
  dirs <- file.path(wd, c("tmp", "cache"))
  for (d in dirs) dir.create(d, showWarnings = FALSE)
  unlink(pdf)
  # letters that a font does not have are taken from the next one
  fonts <- unique(c(metadata$font, default_font, fn_script_fonts(metadata)))
  metadata$font <- as.list(fonts)
  yaml::write_yaml(metadata, file.path(wd, "preview.yml"))

  # fonts installed on the computer are not used, so that a flyer looks the same everywhere
  steps <- list(list(
    command = quarto::quarto_path(),
    args = c("render", "preview.qmd", "--to", layout, "--metadata-file", "preview.yml"),
    env = fn_env(
      TMPDIR = dirs[1], XDG_CACHE_HOME = dirs[2], DENO_DIR = file.path(dirs[2], "deno"),
      TYPST_IGNORE_SYSTEM_FONTS = "true"
    ),
    error = "The flyer could not be created. Check the text and uploaded images."
  ))
  downloads <- lapply(setdiff(fonts, default_font), function(font) {
    if (dir.exists(fn_font_dir(wd, font))) return(NULL)
    list(
      command = file.path(R.home("bin"), "Rscript"),
      args = c(
        "-e", "a <- commandArgs(TRUE); source(a[1]); fn_download_font(a[2], a[3])",
        normalizePath("functions.r"), font, fn_font_dir(wd, font)
      ),
      env = "current",
      error = paste0("The font '", font, "' could not be downloaded from Google Fonts."),
      # without a font for a writing system, the rest of the text can still be printed
      optional = font != fonts[1]
    )
  })
  steps <- c(Filter(Negate(is.null), downloads), steps)

  promises::promise(function(resolve, reject) {
    fail <- function(message) reject(shiny::safeError(message))

    start <- function() {
      if (isTRUE(job$stopped)) return(fail("Rendering was stopped."))
      if (render_state$running >= render_limit) return(later::later(start, 0.3))
      render_state$running <- render_state$running + 1
      job$started <- Sys.time()
      run(1)
    }

    finish <- function(message = NULL) {
      render_state$running <- render_state$running - 1
      if (is.null(message)) resolve(pdf) else fail(message)
    }

    run <- function(i) {
      step <- steps[[i]]
      job$process <- tryCatch(
        processx::process$new(
          step$command, step$args, wd = wd, env = step$env, stdout = log, stderr = "2>&1", cleanup_tree = TRUE
        ),
        error = function(e) NULL
      )
      if (is.null(job$process)) return(finish("Quarto could not be started."))
      wait(i)
    }

    wait <- function(i) {
      late <- difftime(Sys.time(), job$started, units = "secs") > timeout
      if (job$process$is_alive() && !late) return(later::later(function() wait(i), 0.2))
      if (late) try(job$process$kill_tree(), silent = TRUE)
      if (isTRUE(job$stopped)) return(finish("Rendering was stopped."))
      if (late) return(finish("The flyer took too long to create."))
      failed <- !identical(job$process$get_exit_status(), 0L)
      if (failed && !isTRUE(steps[[i]]$optional)) return(finish(steps[[i]]$error))
      if (i < length(steps)) return(run(i + 1))
      finish(if (!file.exists(pdf)) steps[[i]]$error)
    }

    start()
  })
}

#' Stop a render that is running or waiting
#' @param job Environment used by fn_render
#'
fn_render_stop <- function(job) {
  job$stopped <- TRUE
  if (is.null(job$process)) return(invisible())
  try(job$process$kill_tree(), silent = TRUE)
  # files can be written until the process has ended
  job$process$wait(2000)
  invisible()
}

# set defaults -----------------------------------------------------------------

#' Get asset choices from a directory
#' @param directory The directory to search for assets.
#' @param label_none The label to use for the "none" option.
#' @param pattern The pattern to match files.
#' @return A named vector of asset choices.
#'
get_asset_choices <- function(directory, label_none = "none", pattern = "\\.(png|jpe?g|gif|svg)$") {
  if (!dir.exists(directory)) {
    out <- ""
    names(out) <- label_none
    return(out)
  }
  files <- list.files(directory, pattern = pattern, full.names = TRUE)
  values <- c("", files)
  labels <- c(label_none, tools::file_path_sans_ext(basename(files)))
  names(values) <- labels
  values
}

#' Build picker metadata for asset selection
#' @param values A named vector of asset values.
#' @return A data frame with metadata for the picker input.
#'
build_picker_metadata <- function(values) {
  df <- data.frame(
    value = values,
    label = names(values),
    path = sub("^www/", "", values),
    stringsAsFactors = FALSE
  )
  df$img <- ifelse(
    df$path == "",
    sprintf("<div class='image-picker-inner'>%s</div>", df$label),
    sprintf("<img class='image-picker-outer' src='%s'><div class='image-picker-inner'>%s</div></img>", df$path, df$label)
  )
  df
}

#' Sanitize text input
#' @param value Text input to sanitize
#' @return Sanitized text or NULL
#'
sanitize_text <- function(value) {
  if (is.null(value)) return(NULL)
  trimmed <- trimws(value)
  if (identical(trimmed, "")) return(NULL)
  trimmed
}

#' Sanitize text that can have headings, lists and several paragraphs
#' @param value Text input to sanitize
#' @details Quarto only keeps headings, lists and paragraphs if the text ends with a line break.
#' @return Sanitized text or NULL
#'
sanitize_block_text <- function(value) {
  value <- sanitize_text(value)
  if (is.null(value)) return(NULL)
  paste0(value, "\n")
}

# numeric settings, the limits are used by the inputs and checked before rendering
number_settings <- list(
  in_logo_height = list(label = "Logo height", value = 10, min = 5, max = 40, step = 1, unit = "mm", help = "Height of the logo."),
  in_artwork_height = list(label = "Artwork height", value = 55, min = 10, max = 100, step = 1, unit = "mm", help = "Height of the artwork. Artwork that is higher than the banner is also shown behind the title."),
  in_fontsize = list(label = "Base font size", value = 13, min = 8, max = 20, step = 0.5, unit = "pt", help = "All text sizes are relative to this.")
)

#' Slider for a numeric setting
#' @param id Name of the setting
#'
fn_slider_input <- function(id) {
  x <- number_settings[[id]]
  shiny::sliderInput(id, paste0(x$label, " (", x$unit, ")"), value = x$value, min = x$min, max = x$max, step = x$step, width = "100%")
}

#' Value of a numeric setting with its unit, stops if it is outside the limits
#' @param input Shiny input
#' @param id Name of the setting
#'
fn_number <- function(input, id) {
  x <- number_settings[[id]]
  value <- input[[id]]
  valid <- is.numeric(value) && length(value) == 1 && is.finite(value) && value >= x$min && value <= x$max
  if (!valid) shiny::validate(paste0(x$label, " must be a number between ", x$min, " and ", x$max, "."))
  paste0(value, x$unit)
}

#' Check for a hexadecimal color
#' @param x Text
#'
fn_is_color <- function(x) {
  is.character(x) && length(x) == 1 && grepl("^#([0-9a-fA-F]{3,4}|[0-9a-fA-F]{6}|[0-9a-fA-F]{8})$", x)
}

#' Compact a list by removing NULL elements
#' @param x List to compact
#' @return Compacted list
#'
compact_list <- function(x) {
  x[!vapply(x, is.null, logical(1))]
}

# height of the banner behind the logo in mm
banner_height <- 40

#' Layouts of the flyer, which are formats of the Quarto extensions
layouts <- c("Bands" = "nbis-flyer-typst", "Cards" = "nbis-flyer-cards-typst")

# start values of the inputs, also used by reset
next_year <- as.integer(format(Sys.Date(), "%Y")) + 1L
defaults <- list(
  layout = layouts[[1]],
  subtitle = "NBIS • TRAINING",
  title = "Workshop On Data Analysis",
  description = "Join us for an in-depth workshop on data analysis techniques and tools. Over several sessions, we will combine short lectures with hands-on exercises. By the end of the workshop, you will have practical experience working with real-world datasets.",
  date_range = paste("10-15 June", next_year),
  location = "Uppsala, Sweden",
  info = "www.website.com/workshop",
  deadline = paste("03 May", next_year),
  content = "**This course** combines lectures, demonstrations, and guided practicals that follow a structured syllabus. We will start with core *data handling* and visualization, then move on to exploratory data analysis, statistical modelling, and reporting. Each module includes clearly defined learning objectives, recommended readings, and example datasets to support self-study.

Participants are selected based on motivation, relevance to their current projects, and basic familiarity with data analysis tools. For more information about NBIS training and upcoming courses, visit <https://nbis.se/training/>.",
  footer_left = paste(format(Sys.Date(), "%Y"), "• NBIS"),
  footer_right = "education@nbis.se",
  background = "www/backgrounds/specky.jpg",
  artwork = "www/artwork/dna.png",
  logo = "www/logos/nbis.svg",
  font = default_font,
  color_text = "#1D293D",
  color_info = "#E9F2D1",
  color_accent = "#4C6B12"
)

#' Keep the browser from filling in the inputs
#'
#' After a refresh, some browsers put old values back by the position of an input in the page. The
#' values can then end up in other inputs, also from another app that had the same address.
#' @param ui The user interface
#' @return The user interface, with autocomplete turned off for all inputs
#'
fn_autocomplete_off <- function(ui) {
  query <- htmltools::tagQuery(ui)
  for (tag in c("input", "select", "textarea")) query$find(tag)$addAttrs(autocomplete = "off")
  # the language of the page is an attribute, which the query does not keep
  structure(query$allTags(), lang = attr(ui, "lang", exact = TRUE))
}
