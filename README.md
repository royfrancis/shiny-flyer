# shiny-flyer

[![ghcr](https://github.com/royfrancis/shiny-flyer/actions/workflows/ghcr.yml/badge.svg)](https://github.com/royfrancis/shiny-flyer/actions/workflows/ghcr.yml) [![dockerhub](https://github.com/royfrancis/shiny-flyer/actions/workflows/dockerhub.yml/badge.svg)](https://github.com/royfrancis/shiny-flyer/actions/workflows/dockerhub.yml) [![docker-hub](https://img.shields.io/docker/image-size/royfrancis/shiny-flyer?label=dockerhub)](https://hub.docker.com/r/royfrancis/shiny-flyer)

A Shiny/Quarto web app to create NBIS workshop flyers.

![](preview.webp)

## Running the app

### Run online

Click [here](https://flyer.serve.scilifelab.se) to access an online instance of this app. This link may not always be active.

### Run in a docker container

```
docker run --platform=linux/amd64 --rm -p 3838:3838 royfrancis/shiny-flyer:latest
```

The app should be available through a web browser at `http://localhost:3838`.

### Run in R

Install [pixi](https://pixi.sh), then run this in the root directory of this repo. It installs R, Quarto and the R packages, and starts the app at `http://127.0.0.1:3838`.

```
pixi run shiny
```

To use your own R and Quarto, install the following R packages and run the app using `shiny::runApp()`. This repo is not an R package.

```
install.packages(c("shiny", "bslib", "quarto", "markdown", "colourpicker", "shinyWidgets", "later", "promises", "processx", "yaml"))
```

### Build a docker image

```
docker build --platform=linux/amd64 -t shiny-flyer:latest .
docker run --platform=linux/amd64 --rm -p 3838:3838 shiny-flyer:latest
```

A new version tag, for example `v1.2.3`, builds the image and pushes it to GitHub Container Registry and Docker Hub.

## Fonts

Lato is included in the app. Any other font from [Google Fonts](https://fonts.google.com) can be selected under *Styling*. The names in the list are in `google-fonts.txt`.

The interface of the app uses Geist, which is in `www/fonts`.

Letters that a font does not have are taken from Lato. Other writing systems (such as Chinese, Arabic and Hindi), symbols and emoji are printed with Noto fonts, which are downloaded when a text needs them. The server needs internet access to download fonts. The text is not sent to Google.

## User data

- Uploaded images, downloaded fonts and PDFs are kept in a separate temporary folder for each user. The folder is deleted when the user closes the app, and all folders are deleted when the app is stopped, also if it is killed.
- A PDF can only be opened through the session that created it.

## Flyer template

The flyer uses the [quarto-typst-flyer](https://github.com/royfrancis/quarto-typst-flyer) extension, which has two layouts: bands and cards. The layout is selected under *Styling*. All images in `www/backgrounds`, `www/artwork`, `www/banners` and `www/logos` are listed in the app. Artwork is placed in the top right corner and needs a transparent background. Banners fill the strip behind the logo and can only be used with bands.

## Acknowledgements

This app is built using R, [Shiny](https://shiny.posit.co/), [Quarto](https://quarto.org/) and [Typst](https://typst.app).

---

2027 • NBIS
