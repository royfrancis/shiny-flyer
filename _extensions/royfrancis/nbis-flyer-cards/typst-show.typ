#show: nbis-flyer-cards.with(
  $if(subtitle)$
    subtitle: [$subtitle$],
  $endif$

  $if(title)$
    title: [$title$],
  $endif$

  $if(document-title)$
    document-title: [$document-title$],
  $endif$

  $if(description)$
    description: [$description$],
  $endif$

  $if(content)$
    content: [$content$],
  $endif$

  $if(flyer-notes)$
    notes: (
      $for(flyer-notes)$
        [$it$],
      $endfor$
    ),
  $endif$

  $if(date-range)$
    date-range: [$date-range$],
  $endif$

  $if(location)$
    location: [$location$],
  $endif$

  $if(info)$
    info: [$info$],
  $endif$

  $if(deadline)$
    deadline: [$deadline$],
  $endif$

  $if(bg-image)$
    bg-image: $bg-image$,
  $endif$

  $if(logo-image)$
    logo-image: $logo-image$,
  $endif$

  $if(logo-height)$
    logo-height: $logo-height$,
  $endif$

  $if(banner-height)$
    banner-height: $banner-height$,
  $endif$

  $if(art-image)$
    art-image: $art-image$,
  $endif$

  $if(art-height)$
    art-height: $art-height$,
  $endif$

  $if(footer-left)$
    footer-left: [$footer-left$],
  $endif$

  $if(footer-right)$
    footer-right: [$footer-right$],
  $endif$

  $if(lang)$
    lang: "$lang$",
  $endif$

  $if(region)$
    region: "$region$",
  $endif$

  $if(font)$
    font: $font$,
  $endif$

  $if(font-size)$
    font-size: $font-size$,
  $endif$

  $if(text-color)$
    text-color: "$text-color$",
  $elseif(color-text)$
    text-color: "$color-text$",
  $endif$

  $if(info-color)$
    info-color: "$info-color$",
  $elseif(color-info)$
    info-color: "$color-info$",
  $endif$

  $if(accent-color)$
    accent-color: "$accent-color$",
  $endif$
)
