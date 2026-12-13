# Garmin Watch

Cada pasta em `faces/` é um projeto Connect IQ independente, com manifesto, código Monkey C e recursos próprios.

## Maré · fēnix 8 43 mm

![Proposta visual do Maré em português](faces/mare/art/preview.png)

Prévia em 416 × 416 px com dados ilustrativos. O projeto-base exibe hora e data. A composição acima, o vento em nós, os batimentos e a bateria aguardam aprovação visual.

O idioma acompanha o relógio. O recurso padrão é inglês. Os pacotes `por` e `spa` usam português do Brasil e espanhol. A [referência do fēnix 8 de 43 mm](https://developer.garmin.com/connect-iq/device-reference/fenix843mm/) usa o código único `por` para português.

## Ambiente Linux x86_64

Instale Java, OpenSSL, GNU Make, curl e unzip. Consulte os [termos e instruções do SDK Garmin](https://developer.garmin.com/connect-iq/sdk/). Se faltar `libjpeg.so.8`, o instalador usa `ar`, `tar` e `zstd` para extrair a biblioteca em `.ciq/`.

1. Execute `make setup` para preparar o SDK 9.3.1 e a chave privada local. Guarde um backup da chave `.ciq/developer_key.der` em local seguro. Para reutilizar uma chave existente, defina `KEY` com o caminho absoluto.
2. Execute `make manager`, entre na sua conta Garmin e baixe **fēnix 8 43mm** em **Devices**. Confirme que existe `~/.Garmin/ConnectIQ/Devices/fenix843mm/compiler.json`.
3. Execute `make build`. O resultado fica em `build/mare/fenix843mm/mare.prg`.
4. Abra `make simulator` e, em outro terminal, execute `make test` e `make run`. Troque o idioma no simulador entre inglês, português e espanhol para conferir o calendário.

`make lint` compila o código e os testes sem selecionar dispositivo. Sem o perfil instalado, o compilador pode avisar que desconhece o ID. Essa verificação não valida o aparelho nem executa os testes.

`make release` gera `build/mare/fenix843mm/mare-release.prg`. Os produtos de compilação, o SDK e as chaves ficam fora do Git.

## Desenvolvimento

- Para outro mostrador, crie `faces/<nome>/` com seu próprio `manifest.xml`, ID exclusivo, `monkey.jungle`, `source/` e `resources/`. Compile com `make build FACE=<nome> DEVICE=<id>`.
- Para usar outro SDK, defina `SDK` com a pasta que contém `bin/monkeyc`.
- Para regenerar a prévia e o ícone, execute `faces/mare/art/render.sh` com GJS, librsvg e Fontconfig. Os SVGs e a ilustração estão em `faces/mare/art/`. A fonte [Barlow Condensed](https://github.com/google/fonts/tree/main/ofl/barlowcondensed) inclui a [licença OFL](faces/mare/art/OFL.txt).
