# Versions

## v1.1.0

- 2026-12-29
- Flyer
    - Two layouts: bands and cards
    - The info link is shown as "Read more and apply" below date, location and deadline instead of in a box
    - Sections in the content are placed in two columns
    - Artwork in the top right corner can be used instead of a banner. Its height can be changed
    - Accent color for labels and icons
- Fonts
    - Any font from Google Fonts can be selected
    - Other writing systems, symbols and emoji are printed with Noto fonts
    - A message is shown if a font can not be downloaded or if letters are missing
- Interface
    - The app can be used while a preview is created
    - A message is shown if the flyer has more than one page
    - Update, Reset and Download stay at the bottom of the sidebar
    - Reset asks for confirmation and also clears uploaded images
    - White sidebar and Geist as interface font
    - Added a favicon
- Deployment
    - R 4.6.2 and Quarto 1.11.10
    - The Shiny Server config is used again
    - Images are only built from version tags
    - The dockerfile is moved from `docker` to the main folder
    - Added a pixi environment to run the app locally
- Other
    - Files of all users are also deleted when the app is stopped
    - Only 6 Lato font files are included

## v1.0.4

- 2025-12-18
- The app is copied to `/srv/shiny-server/` in the container and the config is disabled

## v1.0.3

- 2025-12-18
- Changed port from 8787 to 3838

## v1.0.2

- 2025-12-18
- The container runs Shiny Server

## v1.0.1

- 2025-12-16
- Added a shiny user to the container

## v1.0.0

- 2025-12-14
- First version
