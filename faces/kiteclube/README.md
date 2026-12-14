# Kiteclube Tremembé

Mostrador inspirado na Praia de Tremembé, Icapuí (CE).

- **Garmin** — [54 perfis AMOLED circulares](manifest.xml) de 360, 390, 416, 454 e 466 px. Veja a [prévia](art/preview.png) e as [capturas do simulador](store/screens/).
- **LIFE** — [fundos e instalação pelo Da Fit](dafit/README.md). A hora e os campos disponíveis dependem do editor.

## Garmin Connect IQ

O mostrador usa a hora do relógio em 12 ou 24 horas, dia da semana, dia do mês e bateria. O vento em nós vem de `Weather.getCurrentConditions()` da Garmin. Sem leitura, aparece `-- kn`. A estação Wind Monitor do clube não está integrada. Em repouso ficam a hora e a data. Idiomas disponíveis em português, inglês e espanhol.

## Instagram

Com o mostrador ativo, mantenha o dedo sobre o logotipo ou [@kiteclube](https://www.instagram.com/kiteclube/). Aponte a câmera do celular para o QR Code. Para fechar, mantenha o dedo em qualquer ponto da tela. O relógio volta à hora após 15 segundos ou ao entrar em repouso.

O gesto depende de tela sensível ao toque e suporte a [WatchFaceDelegate.onPress](https://developer.garmin.com/connect-iq/api-docs/Toybox/WatchUi/WatchFaceDelegate.html#onPress-instance_function) a partir do Connect IQ 4.2. Nos demais modelos o perfil permanece escrito no mostrador. O QR contém a URL pública, sem redirecionador ou comunicação do relógio com o Instagram.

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

Use o [hero](store/hero-1440x720.jpg), a [capa](store/cover-500x500.png), as [sete capturas do fēnix 9 Pro de 51 mm](store/screens/) e os [textos em três idiomas](store/listing.md). A capa e o hero usam dados ilustrativos.

## Arte

A marca vem do [perfil do clube](https://www.instagram.com/kiteclube/). A ilustração de base, o mockup e o hero foram gerados com ImageGen ([prompts](art/prompt.txt)). As quatro linhas da vela estão em [tremembe.svg](art/tremembe.svg). O layout está em [face.svg](art/face.svg).

Para regenerar os recursos e as prévias, use GJS, librsvg, Fontconfig e ImageMagick. Na raiz do projeto, com um ambiente virtual Python ativo, execute os comandos abaixo.

```sh
python3 -m pip install -r faces/kiteclube/art/requirements.txt
faces/kiteclube/art/render.sh
faces/kiteclube/dafit/render.sh
python3 faces/kiteclube/art/check.py
```

O gerador reutiliza as fontes [Barlow Condensed](../mare/art/OFL.txt) e as máscaras de repouso do Maré. O endereço do perfil fica em [instagram.py](art/instagram.py). O teste decodifica os QR Codes dos recursos Garmin, da captura do simulador e das fotos do Da Fit e confere o endereço nas três descrições da loja.
