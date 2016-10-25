#######################################
#
# Skrypt kompilujący poszczególne pliki wiki GitHub-a w jeden dokument HTML/PDF:
# - dodając nagłówki na podstawie nazw plików
# - korygując odniesienia do obrazków, tak by pandoc mógł je znaleźć lokalnie
# - korygując linki wewnątrz dokumentu (HTML) lub usuwając linki wewnątrz dokumentu (PDF)
#
#######################################

# możliwe wartości: html/pdf
format = 'html'

#######################################

pliki = list.files('.', '^[0-9].*md$')
kolejnosc = substr(paste0(gsub('[^0-9]', '', pliki), '00000'), 1, 6)
pliki = c('Home.md', pliki[order(kolejnosc)])
razem = character()
for (plik in pliki) {
  tytul = paste0('# <a id="', sub('[.]md$', '', plik), '"></a>', gsub('-', ' ', sub('[.]md$', '', plik)))
  if (plik == 'Home.md') {
    tytul = '# MLAK - pakiet dedykowany obsłudze ogólnopolskiego systemu monitorowania Ekonomicznych Losów Absolwentów szkół wyższych'
  }
  razem = c(
    razem, 
    c('', tytul, ''),
    readLines(plik)
  )
}
razem = gsub('[(]https://raw.githubusercontent.com/wiki/zozlak/MLAK/(.+)[.]png[)]', '(\\1.png)', razem)
if (format == 'pdf') {
  razem = gsub('\\[(.*)\\]\\(https://github.com/zozlak/MLAK/wiki/.*\\)', '\\1', razem)
}else {
  razem = gsub('[(]https://github.com/zozlak/MLAK/wiki/(.*)[)]', '(#\\1)', razem)
}
writeLines(razem, 'razem.md')
rmarkdown::render(
  input = 'razem.md', 
  output_format = eval(ifelse(format == 'pdf', quote(rmarkdown::pdf_document()), quote(rmarkdown::html_document()))),
  output_file = ifelse(format == 'pdf', 'razem.pdf', 'razem.html')
)
