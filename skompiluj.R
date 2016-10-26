#######################################
#
# Skrypt kompilujący poszczególne pliki wiki GitHub-a w jeden dokument HTML/PDF:
# - dodając nagłówki na podstawie nazw plików
# - korygując odniesienia do obrazków, tak by pandoc mógł je znaleźć lokalnie
# - korygując linki wewnątrz dokumentu (HTML) lub usuwając linki wewnątrz dokumentu (PDF)
#
#######################################

# możliwe wartości: html/pdf
format = 'pdf'
tytul = 'MLAK - pakiet dedykowany obsłudze ogólnopolskiego systemu monitorowania Ekonomicznych Losów Absolwentów szkół wyższych'
  
#######################################

rozdzialy = c('# 1. Dokumentacja użytkownika', '# 2. Dokumentacja techniczna')
nrRozdzialu = 0

razem = c('---', paste0('title: ', tytul), 'output:', '  html_document:', '  pdf_document:', '    toc: yes', '    toc_depth: 1', '---', '')
if (format == 'html') {
  razem = c(razem, readLines('Home.md'))
  razem = sub('^## (.+)', '1. **\\1**', razem)
  razem = sub('^( *)[*]', '    \\1 1.', razem)
  razem = razem[-grep('^ *$', razem)]
}

pliki = list.files('.', '^[0-9].*md$')
kolejnosc = substr(paste0(gsub('[^0-9]', '', pliki), '00000'), 1, 6)
pliki = c(pliki[order(kolejnosc)])
for (plik in pliki) {
  nr = as.numeric(substr(plik, 1, 1))
  if (nrRozdzialu != nr) {
    nrRozdzialu = nr
    razem = c(razem, '', rozdzialy[nrRozdzialu], '')
  }
  tytul = paste0('# <a id="', sub('[.]md$', '', plik), '"></a>', gsub('-', ' ', sub('[.]md$', '', plik)))
  razem = c(razem, '', tytul, '', readLines(plik))
}

razem = gsub('[(]https://raw.githubusercontent.com/wiki/zozlak/MLAK/(.+)[.]png[)]', '(\\1.png)', razem)
if (format == 'pdf') {
  razem = gsub('\\[([^]]*)\\]\\(https://github.com/zozlak/MLAK/wiki/[^)]*\\)', '\\1', razem)
}else {
  razem = gsub('[(]https://github.com/zozlak/MLAK/wiki/([^)]*)[)]', '(#\\1)', razem)
}
writeLines(razem, 'razem.md')

if (format == 'pdf') {
  of = rmarkdown::pdf_document(toc = TRUE, toc_depth = 1)
} else {
  of = rmarkdown::html_document()
}
rmarkdown::render(input = 'razem.md', output_format = of, output_file = ifelse(format == 'pdf', 'razem.pdf', 'razem.html'))
