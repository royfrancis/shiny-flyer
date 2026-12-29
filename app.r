## shiny-flyer: A Shiny app to create flyers for NBIS workshops
## Roy Francis

library(shiny)
library(bslib)
library(quarto)
library(markdown)
library(colourpicker)
library(shinyWidgets)

Sys.setlocale("LC_ALL", "en_US.UTF-8")
source("functions.r")
# temporary files are also deleted when the app is killed
fn_clean_after_exit(tempdir())

image_url <- "https://raw.githubusercontent.com/royfrancis/shiny-flyer/HEAD/www/seo.jpg"
image_types <- c("image/png", "image/jpeg", "image/gif", "image/svg+xml")

background_choices <- get_asset_choices("www/backgrounds")
df_background <- build_picker_metadata(background_choices)
# banners fill the strip behind the logo, artwork is placed in the corner
banner_choices <- get_asset_choices("www/banners")[-1]
names(banner_choices) <- paste("banner", names(banner_choices))
artwork_choices <- c(get_asset_choices("www/artwork"), banner_choices)
df_artwork <- build_picker_metadata(artwork_choices)
logo_choices <- get_asset_choices("www/logos", pattern = "\\.svg$")
df_logo <- build_picker_metadata(logo_choices)

# the input is created once, since the list is long. Shiny warns about long lists.
fonts <- c(default_font, readLines("google-fonts.txt"))
input_font <- suppressWarnings(selectizeInput(
  "in_font", "Font", choices = fonts, selected = defaults$font, width = "100%",
  options = list(maxOptions = length(fonts))
))

## ui --------------------------------------------------------------------------

ui <- page_fluid(
  title = "NBIS Flyer",
  theme = bs_theme(
    preset = "zephyr", primary = "#A7C947",
    # the font is in www/fonts, so that the page does not need to load it from Google Fonts
    base_font = font_collection("Geist", "system-ui", "sans-serif"), "web-font-path" = "false"
  ),
  tags$head(
    tags$meta(property = "og:title", content = "NBIS Flyer"),
    tags$meta(property = "og:description", content = "Generate NBIS training flyers"),
    tags$meta(property = "og:image", content = image_url),
    tags$link(rel = "icon", type = "image/png", href = "favicon.png"),
    tags$link(rel = "stylesheet", type = "text/css", href = "styles.css")
  ),
  lang = "en",
  card(
    class = "app-card",
    full_screen = TRUE,
    card_header(
      class = "app-card-header",
      tags$div(
        class = "app-header",
        span(tags$img(src = "logos/nbis.svg", style = "height:18px;"), style = "vertical-align:top;display:inline-block;"),
        span(tags$h5("•", style = "margin:0px;margin-left:6px;margin-right:6px;"), style = "vertical-align:top;display:inline-block;"),
        span(tags$h5("Flyer", style = "margin:0px;"), style = "vertical-align:middle;display:inline-block;")
      )
    ),
    layout_sidebar(
      sidebar = sidebar(
        width = 340,
        accordion(
          id = "settings",
          open = "Event details",
          accordion_panel(
            "Event details",
            icon = icon("calendar", class = "fa-fw"),
            textInput("in_subtitle", "Subtitle", defaults$subtitle, width = "100%"),
            textInput("in_title", "Title", defaults$title, width = "100%"),
            textAreaInput("in_description", "Description", defaults$description, rows = 3, width = "100%"),
            layout_columns(
              textInput("in_date_range", "Date range", defaults$date_range),
              textInput("in_location", "Location", defaults$location)
            ),
            layout_columns(
              textInput("in_info", "Info URL", defaults$info),
              textInput("in_deadline", "Apply by", defaults$deadline)
            ),
            textAreaInput("in_content", "Content", defaults$content, rows = 3, width = "100%"),
            layout_columns(
              textInput("in_footer_left", "Footer left", defaults$footer_left),
              textInput("in_footer_right", "Footer right", defaults$footer_right)
            )
          ),
          accordion_panel(
            "Styling",
            icon = icon("palette", class = "fa-fw"),
            tooltip(
              selectInput("in_layout", "Layout", choices = layouts, selected = defaults$layout, width = "100%"),
              "Bands have the full width of the page. Cards are white boxes on a colored page.",
              placement = "right"
            ),
            layout_columns(
              selectInput("in_background_option", "Background", choices = c("Select", "Upload"), selected = "Select"),
              uiOutput("ui_background")
            ),
            layout_columns(
              selectInput("in_artwork_option", "Artwork", choices = c("Select", "Upload"), selected = "Select"),
              uiOutput("ui_artwork")
            ),
            tooltip(fn_slider_input("in_artwork_height"), number_settings$in_artwork_height$help, placement = "right"),
            layout_columns(
              selectInput("in_logo_option", "Logo", choices = c("Select", "Upload"), selected = "Select"),
              uiOutput("ui_logo")
            ),
            tooltip(fn_slider_input("in_logo_height"), number_settings$in_logo_height$help, placement = "right"),
            tooltip(
              input_font,
              "Type to search all Google fonts. Letters that a font does not have are taken from another font.",
              placement = "right"
            ),
            tooltip(fn_slider_input("in_fontsize"), number_settings$in_fontsize$help, placement = "right"),
            layout_columns(
              tooltip(
                colourInput("in_color_text", "Text color", value = defaults$color_text),
                "Color for all text. A hexadecimal value."
              ),
              tooltip(
                colourInput("in_color_info", "Band color", value = defaults$color_info),
                "Color for the banner and dates, or for the page with cards. A hexadecimal value."
              )
            ),
            layout_columns(
              tooltip(
                colourInput("in_color_accent", "Accent color", value = defaults$color_accent),
                "Color for labels and icons. A hexadecimal value."
              ),
              col_widths = 6
            )
          )
        ),
        popover(
          div(class = "help-note", HTML("<span><i class='fa fa-circle-info'></i></span><span style='margin-left:5px;'>Input guide</span>")),
          includeMarkdown("help.md"),
          title = "Input guide"
        ),
        # stays at the bottom while the inputs scroll
        div(
          class = "sidebar-actions",
          tooltip(
            input_task_button("btn_run", "Update", label_busy = "Creating preview ...", class = "w-100"),
            "Preview the flyer",
            placement = "top"
          ),
          layout_columns(
            style = "margin-top:5px;",
            tooltip(actionButton("btn_reset", "Reset", class = "btn-warning w-100"), "Reset all inputs", placement = "bottom"),
            uiOutput("ui_download"),
            col_widths = c(4, 8)
          )
        )
      ),
      uiOutput("out_pdf", fill = TRUE)
    ),
    card_footer(
      class = "app-footer",
      div(
        class = "help-note",
        paste0(format(Sys.time(), "%Y"), " NBIS • Version: ", fn_version()),
        HTML("• <a href='https://github.com/royfrancis/shiny-flyer' target='_blank'><i class='fab fa-github'></i></a> • <a href='mailto:roy.francis@nbis.se' target='_blank'><i class='fa fa-envelope'></i></a>")
      )
    )
  )
)
ui <- fn_autocomplete_off(ui)

## -----------------------------------------------------------------------------
## server ----------------------------------------------------------------------

server <- function(session, input, output) {
  ## content block -------------------------------------------------------------
  ## create working directory, removed when the session ends

  wd <- fn_dir(session)
  job <- new.env()
  session$onSessionEnded(function() {
    cat(paste0("Removing working directory: ", wd, " ...\n"))
    fn_render_stop(job)
    fn_remove_dir(wd)
  })
  copy_dirs(wd)

  # image inputs are created again when this changes
  reset_n <- reactiveVal(0L)

  ## OBS: uploads --------------------------------------------------------------
  ## a file input that is created again keeps its last value on the server, so uploads are kept
  ## here and removed by reset or when the option is changed

  uploads <- reactiveValues()
  image_kinds <- c("background", "artwork", "logo")
  lapply(image_kinds, function(kind) {
    id <- paste0("in_", kind, "_upload")
    observeEvent(input[[id]], {
      uploads[[kind]] <- input[[id]]
    })
    observeEvent(input[[paste0("in_", kind, "_option")]], {
      uploads[[kind]] <- NULL
    }, ignoreInit = TRUE)
  })

  ## UI: ui_background, ui_artwork, ui_logo ------------------------------------
  ## ui to select or upload an image

  fn_image_ui <- function(kind, option, choices, metadata) {
    if (option == "Select") {
      shinyWidgets::pickerInput(
        paste0("in_", kind, "_select"), paste("Select", kind),
        choices = choices, selected = defaults[[kind]],
        choicesOpt = list(content = metadata$img), multiple = FALSE
      )
    } else {
      tooltip(
        fileInput(
          paste0("in_", kind, "_upload"), paste("Upload", kind),
          multiple = FALSE, accept = image_types, width = "100%", placeholder = "Upload image"
        ),
        paste0("PNG, JPG, GIF or SVG, up to ", image_limit, " MB."),
        placement = "right"
      )
    }
  }

  output$ui_background <- renderUI({
    reset_n()
    fn_image_ui("background", input$in_background_option, background_choices, df_background)
  })

  output$ui_artwork <- renderUI({
    reset_n()
    fn_image_ui("artwork", input$in_artwork_option, artwork_choices, df_artwork)
  })

  # a banner has to be as high as the strip to fill it
  observeEvent(input$in_artwork_select, {
    is_banner <- input$in_artwork_select %in% banner_choices
    updateSliderInput(session, "in_artwork_height", value = if (is_banner) banner_height else number_settings$in_artwork_height$value)
  }, ignoreInit = TRUE)

  output$ui_logo <- renderUI({
    reset_n()
    fn_image_ui("logo", input$in_logo_option, logo_choices, df_logo)
  })

  # inputs in a closed section are also created again by reset
  for (id in c("ui_background", "ui_artwork", "ui_logo")) {
    outputOptions(output, id, suspendWhenHidden = FALSE)
  }

  ## FN: fn_vars ---------------------------------------------------------------
  ## function to get meta variables

  fn_image <- function(kind, choices) {
    handle_image_asset(
      option = input[[paste0("in_", kind, "_option")]],
      selected_value = input[[paste0("in_", kind, "_select")]],
      choices = choices,
      upload = uploads[[kind]],
      workdir = wd,
      kind = kind
    )
  }

  fn_vars <- reactive({
    validate(need(!is.null(input$in_title) && nzchar(trimws(input$in_title)), "Title is required."))
    validate(need(isTRUE(input$in_font %in% fonts), "The font is not in the list."))
    validate(need(isTRUE(input$in_layout %in% layouts), "The layout is not in the list."))
    is_banner <- input$in_artwork_option == "Select" && isTRUE(input$in_artwork_select %in% banner_choices)
    validate(need(!is_banner || input$in_layout == layouts[["Bands"]], "Banners only fit the layout with bands. Select another artwork."))
    colors <- list(input$in_color_text, input$in_color_info, input$in_color_accent)
    validate(need(all(vapply(colors, fn_is_color, logical(1))), "Colors must be hexadecimal values."))

    compact_list(list(
      subtitle = sanitize_text(input$in_subtitle),
      title = trimws(input$in_title),
      description = sanitize_block_text(input$in_description),
      content = sanitize_block_text(input$in_content),
      "date-range" = sanitize_text(input$in_date_range),
      location = sanitize_text(input$in_location),
      info = sanitize_text(input$in_info),
      deadline = sanitize_text(input$in_deadline),
      font = input$in_font,
      "font-size" = fn_number(input, "in_fontsize"),
      "banner-height" = paste0(banner_height, "mm"),
      "logo-height" = fn_number(input, "in_logo_height"),
      "art-height" = fn_number(input, "in_artwork_height"),
      "footer-left" = sanitize_text(input$in_footer_left),
      "footer-right" = sanitize_text(input$in_footer_right),
      "text-color" = input$in_color_text,
      "info-color" = input$in_color_info,
      "accent-color" = input$in_color_accent,
      "bg-image" = fn_image("background", background_choices),
      "art-image" = fn_image("artwork", artwork_choices),
      "logo-image" = fn_image("logo", logo_choices),
      version = fn_version()
    ))
  })

  ## OBS: btn_run --------------------------------------------------------------
  ## the pdf is created in the background, so that other sessions are not blocked

  # the pdf or the error of the last run, the number of the reset it belongs to, and letters that
  # no font has
  store <- reactiveValues(result = NULL, run = 0L, reset = 0L, letters = NULL)

  task_pdf <- ExtendedTask$new(function(vars, layout) {
    fn_render(wd, vars, layout, job)
  })
  bind_task_button(task_pdf, "btn_run")

  observeEvent(input$btn_run, {
    # the last preview is kept when an input is not valid
    vars <- tryCatch(fn_vars(), validation = function(e) {
      showNotification(conditionMessage(e), type = "error", duration = 8)
      NULL
    })
    req(vars)
    store$run <- store$run + 1L
    store$reset <- reset_n()
    store$letters <- fn_unknown_letters(vars)
    task_pdf$invoke(vars, input$in_layout)
  })

  observeEvent(task_pdf$status(), {
    if (!task_pdf$status() %in% c("success", "error")) return()
    # a result that is ready after a reset is not used
    if (store$reset != reset_n()) return()
    store$result <- tryCatch(
      list(path = task_pdf$result(), run = store$run),
      error = function(e) list(error = conditionMessage(e), run = store$run)
    )
    path <- store$result$path
    if (is.null(path)) return()
    pages <- fn_page_count(path)
    if (pages > 1) {
      showNotification(sprintf("The flyer has %d pages. Use less text or a smaller font size to fit one page.", pages), type = "warning", duration = 10)
    }
    if (fn_font_missing(wd)) {
      showNotification("A font could not be downloaded from Google Fonts. Another font is used, and some letters can be printed as boxes.", type = "warning", duration = 10)
    }
    if (!is.null(store$letters)) {
      showNotification(paste0("No font has these letters and they can be printed as boxes: ", store$letters), type = "warning", duration = 10)
    }
  }, ignoreInit = TRUE)

  ## OUT: out_pdf --------------------------------------------------------------
  ## show pdf, the url is only valid for this session

  fn_pdf_url <- function(path) {
    session$registerDataObj("flyer", path, function(data, req) {
      if (!file.exists(data)) {
        return(httpResponse(404, "text/plain", "Not found"))
      }
      httpResponse(200, "application/pdf", readBin(data, "raw", file.size(data)), list("Cache-Control" = "no-store"))
    })
  }

  output$out_pdf <- renderUI({
    res <- store$result
    if (is.null(res)) return(div(p("Click 'Update' to generate preview.")))
    if (!is.null(res$error)) stop(safeError(res$error))
    tags$iframe(class = "html-fill-item", src = fn_pdf_url(res$path), height = "100%", width = "100%")
  })

  ## DHL: btn_download ---------------------------------------------------------
  ## the button is only active when a pdf is available

  output$ui_download <- renderUI({
    if (!is.null(store$result$path) && task_pdf$status() != "running") {
      downloadButton("btn_download", "Download", style = "width:100%;")
    } else {
      tags$button(class = "btn btn-default", type = "button", disabled = NA, style = "width:100%;", icon("download"), "Download")
    }
  })

  output$btn_download <- downloadHandler(
    filename = "flyer.pdf",
    content = function(file) {
      file.copy(store$result$path, file, overwrite = TRUE)
    }
  )

  ## OBS: btn_reset ------------------------------------------------------------
  ## observer for reset, asks first since all inputs are replaced

  observeEvent(input$btn_reset, {
    showModal(modalDialog(
      title = "Reset all inputs?",
      "All inputs go back to their defaults. Uploaded images and the preview are cleared.",
      footer = tagList(modalButton("Cancel"), actionButton("btn_reset_confirm", "Reset", class = "btn-warning")),
      size = "s"
    ))
  })

  observeEvent(input$btn_reset_confirm, {
    removeModal()
    for (id in c("in_background_option", "in_artwork_option", "in_logo_option")) {
      updateSelectInput(session, id, selected = "Select")
    }
    for (id in c("subtitle", "title", "date_range", "location", "info", "deadline", "footer_left", "footer_right")) {
      updateTextInput(session, paste0("in_", id), value = defaults[[id]])
    }
    for (id in c("description", "content")) {
      updateTextAreaInput(session, paste0("in_", id), value = defaults[[id]])
    }
    for (id in names(number_settings)) {
      updateSliderInput(session, id, value = number_settings[[id]]$value)
    }
    updateSelectizeInput(session, "in_font", selected = defaults$font)
    updateSelectInput(session, "in_layout", selected = defaults$layout)
    for (id in c("color_text", "color_info", "color_accent")) {
      updateColourInput(session, paste0("in_", id), value = defaults[[id]])
    }
    for (kind in image_kinds) uploads[[kind]] <- NULL
    store$result <- NULL
    reset_n(reset_n() + 1L)
  })
}

## launch ----------------------------------------------------------------------

shinyApp(ui = ui, server = server)
