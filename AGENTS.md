# Publicação na Garmin Connect IQ Store

Salve a capa, a imagem hero e as capturas de tela como arquivos individuais em `faces/<nome>/store/`. O usuário seleciona as imagens diretamente na página da Garmin. Não gere um ZIP dos materiais de publicação.

## Dimensões e formatos

Siga as [diretrizes visuais da Garmin](https://developer.garmin.com/brand-guidelines/connect-iq/) e o padrão de entrega deste repositório.

| Arquivo em `store/` | Dimensões | Padrão do projeto |
|---|---|---|
| `hero-1440x720.jpg` | 1440 × 720 px | JPEG sRGB, proporção 2:1 |
| `cover-500x500.png` | 500 × 500 px | PNG sRGB abaixo de 300.000 bytes, fundo sólido colorido e margem de 10 px |
| `screens/*.png` | 500 × 500 px | PNG sRGB, uma captura por arquivo. Gere no máximo 5 capturas por mostrador, somando todos os idiomas e modos de tela. |

A Garmin aceita até 5 imagens em **Screen Images**. Planeje quais telas mostrar antes de gerar os arquivos. Priorize a tela ativa e, quando disponível, o modo de repouso. A capa e o hero ficam fora dessa contagem.

Confira as dimensões, o peso e a legibilidade dos arquivos finais. Preserve a proporção da tela. Mantenha os textos da loja em `store/listing.md` e o pacote compilado em `build/<nome>/<nome>.iq`, fora do Git.
