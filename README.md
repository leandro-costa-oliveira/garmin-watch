# Garmin Watch

Cada pasta em `faces/` é um projeto Connect IQ independente, com manifesto, código Monkey C e recursos próprios.

## Maré · fēnix 8 43 mm

![Maré em português com dados de exemplo](faces/mare/art/preview.png)

O mostrador usa o formato de 12 ou 24 horas do relógio. A data fica à esquerda, com o dia do mês em destaque. O topo mostra o vento em nós com base na última observação meteorológica disponível na Garmin. A faixa inferior exibe batimentos por minuto e bateria. Sem leitura de vento ou pulso, o campo mostra `--`.

### Tela sempre ativa (AoD)

Com o AoD ativado no relógio, o modo de repouso exibe apenas hora e data sobre fundo preto, com traços finos e cores atenuadas. A atualização ocorre a cada minuto, sem consultar o clima, os batimentos ou a bateria. Ao levantar o pulso, a tela completa retorna.

O texto muda de posição em até quatro pixels em relação ao centro. Em cada bloco de 2 × 2 pixels, uma máscara apaga um pixel diferente a cada minuto. Assim, cada pixel descansa ao menos uma vez a cada quatro ciclos. O teste de cobertura considera o disco de 416 px e o [limite de 10% da Garmin](https://developer.garmin.com/connect-iq/api-docs/Toybox/System/DeviceSettings.html#requiresBurnInProtection-var).

### Idiomas

O idioma acompanha o relógio. O recurso padrão é inglês. Os pacotes `por` e `spa` usam português do Brasil e espanhol. A [referência do fēnix 8 de 43 mm](https://developer.garmin.com/connect-iq/device-reference/fenix843mm/) usa o código único `por` para português.

## Ambiente Linux x86_64

Instale Java, OpenSSL, GNU Make, curl e unzip. Consulte os [termos e instruções do SDK Garmin](https://developer.garmin.com/connect-iq/sdk/). Se faltar `libjpeg.so.8`, o instalador usa `ar`, `tar` e `zstd` para extrair a biblioteca em `.ciq/`.

1. Execute `make setup` para preparar o SDK 9.3.1 e a chave privada local. Guarde um backup da chave `.ciq/developer_key.der` em local seguro. Para reutilizar uma chave existente, defina `KEY` com o caminho absoluto.
2. Execute `make manager`, entre na sua conta Garmin e baixe **fēnix 8 43mm** em **Devices**. Confirme que existe `~/.Garmin/ConnectIQ/Devices/fenix843mm/compiler.json`.
3. Execute `make build`. O resultado fica em `build/mare/fenix843mm/mare.prg`.
4. Abra `make simulator` e, em outro terminal, execute `make test` e `make run`. Em **Settings → Language**, confira inglês, português e espanhol. Alterne **Settings → Display Mode → Always-On** e **High Power** para testar o repouso e o retorno.

`make lint` compila o código e os testes com tipos estritos para o dispositivo selecionado. Não exige o simulador aberto. No SDK 9.3.1 para Linux, `monkeydo` pode retornar 1 após uma execução bem-sucedida. Por isso, `make test` exige um resumo final com testes aprovados, zero falhas e zero erros.

## Instalação local

Execute `make release`. Copie apenas `build/mare/fenix843mm/mare-release.prg` para `GARMIN/APPS/` no relógio via USB. Desconecte o relógio e selecione **Maré** na lista de mostradores. Os produtos de compilação, o SDK e as chaves ficam fora do Git.

## Desenvolvimento

- Para outro mostrador, crie `faces/<nome>/` com seu próprio `manifest.xml`, ID exclusivo, `monkey.jungle`, `source/` e `resources/`. Compile com `make build FACE=<nome> DEVICE=<id>`.
- Para usar outro SDK, defina `SDK` com a pasta que contém `bin/monkeyc`.
- Para regenerar a prévia, o fundo, a máscara de repouso e o ícone, execute `faces/mare/art/render.sh` com GJS, librsvg e Fontconfig. Os SVGs e a ilustração estão em `faces/mare/art/`. A fonte [Barlow Condensed](https://github.com/google/fonts/tree/main/ofl/barlowcondensed) inclui a [licença OFL](faces/mare/art/OFL.txt).
- Após mudar fontes ou traduções, gere os caracteres com `python3 faces/mare/art/fonts.py` e confira o limite de pixels com `python3 faces/mare/art/check_aod.py`. Ambos usam Pillow. Os recursos prontos estão no Git.
