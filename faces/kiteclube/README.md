# Kiteclube Tremembé

Mostrador inspirado na Praia de Tremembé, Icapuí (CE).

- **Garmin** — [54 perfis AMOLED circulares](manifest.xml) de 360, 390, 416, 454 e 466 px. Veja a [prévia](art/preview.png) e as [capturas do simulador](store/screens/).
- **LIFE** — [fundos e instalação pelo Da Fit](dafit/README.md). A hora e os campos disponíveis dependem do editor.

## Garmin Connect IQ

O mostrador usa a hora do relógio em 12 ou 24 horas, dia da semana, dia do mês e bateria. O vento em nós vem de `Weather.getCurrentConditions()` da Garmin. Sem leitura, aparece `-- kn`. A estação Wind Monitor do clube não está integrada. Em repouso ficam a hora e a data. Idiomas disponíveis em português, inglês e espanhol.

## Teste local

Na raiz do repositório, com o SDK configurado conforme o [README](../../README.md), execute `make simulator` e em outro terminal use os comandos abaixo.

```sh
make test FACE=kiteclube DEVICE=fenix843mm
make run FACE=kiteclube DEVICE=fenix843mm
make release FACE=kiteclube DEVICE=fenix843mm
```

Para instalar por USB, copie apenas o arquivo `build/kiteclube/<perfil>/kiteclube-release.prg` do modelo correspondente para `GARMIN/Apps/`.

## Publicação

Execute `python3 faces/kiteclube/art/check.py` para conferir métricas de texto, cobertura de pixels em repouso e arquivos de entrega. Com os perfis instalados, `make package FACE=kiteclube` gera o pacote assinado `build/kiteclube/kiteclube.iq`. O envio à loja é manual.

Use o [hero](store/hero-1440x720.jpg), a [capa](store/cover-500x500.png), as [seis capturas do fēnix 9 Pro de 51 mm](store/screens/) e os [textos em três idiomas](store/listing.md). A capa e o hero usam dados ilustrativos.

## Arte

A marca vem do [perfil do clube](https://www.instagram.com/kiteclube/). A ilustração de base e o mockup foram gerados com ImageGen ([prompts](art/prompt.txt)). As quatro linhas da vela estão em [tremembe.svg](art/tremembe.svg). O layout está em [face.svg](art/face.svg).

Para regenerar os recursos e a prévia, execute `faces/kiteclube/art/render.sh` na raiz com GJS, librsvg, Fontconfig e Pillow instalados. O script usa o gerador de fontes, a [Barlow Condensed](../mare/art/OFL.txt) e as máscaras de repouso do Maré. O mockup é independente.
