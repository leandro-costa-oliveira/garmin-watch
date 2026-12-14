# Kiteclube Tremembé

Protótipo para a Praia de Tremembé, Icapuí (CE). A [arte](art/tremembe.png), a [prévia](art/preview.png) e o [mockup](art/conceito.png) são para validação visual. O mockup é uma ilustração de produto com dados fictícios.

O mostrador usa a hora do relógio em 12 ou 24 horas, dia da semana, dia do mês e bateria. O vento em nós vem de `Weather.getCurrentConditions()` da Garmin. Sem leitura, aparece `-- kn`. A estação Wind Monitor do clube não está integrada. Em repouso ficam a hora e a data. Idiomas disponíveis em português, inglês e espanhol.

## Teste local

Na raiz do repositório, com o SDK configurado conforme o [README](../../README.md), execute `make simulator` e em outro terminal use os comandos abaixo.

```sh
make test FACE=kiteclube DEVICE=fenix843mm
make run FACE=kiteclube DEVICE=fenix843mm
make release FACE=kiteclube DEVICE=fenix843mm
```

Perfis disponíveis em `manifest.xml` — `fenix843mm`, `fenix847mm`, `fr265`, `fr265s` e `fr965`. Para instalar por USB, copie apenas o arquivo `build/kiteclube/<perfil>/kiteclube-release.prg` do modelo correspondente para `GARMIN/Apps/`.

## Arte

A marca vem do [perfil do clube](https://www.instagram.com/kiteclube/). A ilustração de base e o mockup foram gerados com ImageGen ([prompts](art/prompt.txt)). As quatro linhas da vela estão em [tremembe.svg](art/tremembe.svg). O layout está em [face.svg](art/face.svg).

Para regenerar os recursos e a prévia, execute `faces/kiteclube/art/render.sh` na raiz com GJS, librsvg, Fontconfig e Pillow instalados. O script usa o gerador de fontes, a [Barlow Condensed](../mare/art/OFL.txt) e as máscaras de repouso do Maré. O mockup é independente.
