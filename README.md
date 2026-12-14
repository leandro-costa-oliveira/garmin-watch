# Garmin Watch

Cada pasta em `faces/` é um projeto Connect IQ independente, com manifesto, código Monkey C e recursos próprios.

## Kiteclube Tremembé

![Kiteclube Tremembé no Garmin](faces/kiteclube/store/hero-1440x720.jpg)

O [Kiteclube Tremembé](faces/kiteclube/README.md) combina a cena de kitesurf em Icapuí com a hora, a data, o vento em nós e a bateria. O projeto Garmin atende a 54 perfis AMOLED circulares. Execute `make package FACE=kiteclube` para gerar o pacote da Connect IQ Store.

Para o LIFE, consulte os [fundos e instruções do Da Fit](faces/kiteclube/dafit/README.md).

## Aracati Run

![Aracati Run em português no Forerunner 265](faces/aracati/art/preview.png) ![Aracati Run em repouso](faces/aracati/art/aod.png)

O pôr do sol no aeroporto de Aracati, visto da estrada perto da Vila Grega, acompanha a hora, a data, o pulso, a distância semanal de corrida e a bateria. O arco mostra o avanço até a meta semanal. Em telas estreitas ou recortadas, uma barra indica o progresso.

O [manifesto](faces/aracati/manifest.xml) inclui os 149 perfis com suporte a mostradores disponíveis no ambiente de compilação. Há 19 formatos de tela, incluindo AMOLED, MIP, LCD e painéis monocromáticos. Nos Instinct com recorte, o corredor ocupa o visor menor. O mostrador acompanha o formato de 12 ou 24 horas e oferece português, inglês e espanhol.

- A semana começa na segunda-feira, pela data local de início de cada corrida. A permissão `UserProfile` dá acesso ao histórico disponível no relógio. O total pode diferir do Garmin Connect se faltarem atividades no dispositivo. A meta inicial é de 50 km e pode ser ajustada de 1 a 999 km.
- Sem suporte ao histórico de atividades, o campo de distância mostra `--`. O mesmo vale para o pulso sem leitura válida. Nenhum dado é enviado pela aplicação.
- Em repouso, ficam apenas hora e data, com atualização por minuto. Em AMOLED com AoD habilitado, o texto muda de posição e uma máscara alterna os pixels apagados. Levantar o pulso restaura a arte e as métricas.

Com o ambiente abaixo instalado, substitua `fr265` pelo modelo desejado.

```sh
make release FACE=aracati DEVICE=fr265
# Com o simulador aberto
make test FACE=aracati DEVICE=fr265
make run FACE=aracati DEVICE=fr265
# Com todos os perfis instalados
make package FACE=aracati
```

Para instalação por USB, use `build/aracati/fr265/aracati-release.prg` apenas no Forerunner 265. O pacote para a loja fica em `build/aracati/aracati.iq`.

Os recursos já estão no Git. Para regenerá-los, use `python3 faces/aracati/art/render.py` com os perfis instalados, Pillow, ImageMagick 7 e as [fontes do Maré](faces/mare/art/OFL.txt). Execute `python3 faces/aracati/art/check.py` para validar textos, máscaras e cobertura de pixels.

## Maré · Garmin AMOLED circular

![Maré em português com dados de exemplo](faces/mare/art/preview.png)

O Maré acompanha o formato de 12 ou 24 horas do relógio. A data fica à esquerda, com o dia do mês em destaque. O topo mostra o vento em nós com base na última observação meteorológica disponível na Garmin. A faixa inferior exibe batimentos por minuto e bateria. Sem leitura de vento ou pulso, o campo mostra `--`.

### Compatibilidade

O [manifesto](faces/mare/manifest.xml) inclui 54 perfis, dos quais 11 são da linha Forerunner. Alguns identificadores abrangem mais de um modelo comercial. Consulte a [lista da Garmin](https://developer.garmin.com/connect-iq/compatible-devices/) para conferir o modelo e a tela.

| Tela | Forerunner | Outros exemplos |
|---|---|---|
| 360 × 360 | 265S | Venu 2S |
| 390 × 390 | 70, 165, 165 Music, 170, 170 Music, 570 de 42 mm | vívoactive 5 e 6, Venu 3S, epix Pro 42 mm, Instinct 3 AMOLED 45 mm |
| 416 × 416 | 265 | fēnix 8 e 9 de 43 mm, fēnix E, epix Gen 2, Venu 2 e 2 Plus |
| 454 × 454 | 570 de 47 mm, 965, 970 | fēnix 8 de 47 e 51 mm, Venu 3, MARQ Gen 3 |
| 466 × 466 | — | fēnix 9 Pro de 51 mm |

A versão atual usa telas redondas AMOLED com Connect IQ a partir de 3.2. Telas retangulares e modelos MIP, como Forerunner 255 e 955, ficam fora desta versão.

### Tela sempre ativa (AoD)

Com o AoD ativado no relógio, o modo de repouso exibe hora e data sobre fundo preto, com traços finos e cores atenuadas. A atualização ocorre a cada minuto, sem consultar o clima, os batimentos ou a bateria. Ao levantar o pulso, a tela completa retorna.

O texto muda de posição em até quatro pixels por eixo em relação ao centro. Em cada bloco de 2 × 2 pixels, uma máscara apaga um pixel diferente a cada minuto. Cada pixel descansa pelo menos uma vez a cada quatro ciclos. O teste de cobertura considera o disco de cada resolução e o [limite de 10% da Garmin](https://developer.garmin.com/connect-iq/api-docs/Toybox/System/DeviceSettings.html#requiresBurnInProtection-var).

### Idiomas

O idioma acompanha o relógio. O padrão é inglês. Os pacotes `por` e `spa` usam português do Brasil e espanhol.

## Ambiente Linux x86_64

Instale Java, Python 3, OpenSSL, GNU Make, curl e unzip. Consulte os [termos e instruções do SDK Garmin](https://developer.garmin.com/connect-iq/sdk/). Se faltar `libjpeg.so.8`, o instalador usa `ar`, `tar` e `zstd` para extrair a biblioteca em `.ciq/`.

1. Execute `make setup` para preparar o SDK 9.3.1 e a chave privada local. Guarde um backup da chave `.ciq/developer_key.der` em local seguro. Para reutilizar uma chave existente, defina `KEY` com o caminho absoluto.
2. Execute `make manager`, entre na sua conta Garmin e baixe o perfil do relógio em **Devices**.
3. Selecione o perfil pelo identificador do manifesto. Sem `DEVICE`, o padrão é `fenix843mm`.

```sh
make build DEVICE=fr265
make release DEVICE=fr265
```

## Instalação por USB

Em `GARMIN/Apps/`, cole o PRG compilado para o modelo exato do relógio. Mesmo relógios com a mesma resolução podem exigir arquivos diferentes.

| Relógio | Arquivo |
|---|---|
| fēnix 8 de 43 mm | `build/mare/fenix843mm/mare-release.prg` |
| Forerunner 265 | `build/mare/fr265/mare-release.prg` |
| Forerunner 265S | `build/mare/fr265s/mare-release.prg` |

Ejete o dispositivo, desconecte o cabo e selecione **Maré** nos mostradores.

## Validação e pacote da loja

```sh
make lint DEVICE=fr265s
make simulator
# Em outro terminal, com o simulador aberto
make test DEVICE=fr265s
make run DEVICE=fr265s
```

Em **Settings → Language**, confira inglês, português e espanhol. Alterne **Settings → Display Mode → Always-On** e **High Power** para testar o repouso e o retorno.

No Linux, se o simulador exibir `Unable to load the simulation files for device fr165`, confira os nomes em `~/.Garmin/ConnectIQ/Devices/fr165/`. A versão testada do perfil referencia `nLists_Yellow_Green.png` em `simulator.json`, mas fornece `nLists_YellowGreen.png`. Um link simbólico com o nome esperado para o arquivo existente permite executar os testes. Esse ajuste se aplica só ao simulador.

`make lint` compila o código e os testes com tipos estritos. No SDK 9.3.1 para Linux, `monkeydo` pode retornar 1 após uma execução bem-sucedida. Por isso, `make test` exige um resumo final com testes aprovados, zero falhas e zero erros.

Com todos os perfis do manifesto instalados, `make package` gera o pacote assinado `build/mare/mare.iq` para a Connect IQ Store. A publicação é manual. Compilações, SDK e chaves ficam fora do Git.

## Desenvolvimento

- Para outro mostrador, crie `faces/<nome>/` com seu próprio `manifest.xml`, ID exclusivo, `monkey.jungle`, `source/` e `resources/`. Compile com `make build FACE=<nome> DEVICE=<id>`.
- Para usar outro SDK, defina `SDK` com a pasta que contém `bin/monkeyc`.
- O Maré usa uma grade de referência de 416 px. O SDK seleciona os recursos nativos de `resources-round-<largura>x<altura>` em tempo de compilação. Os arquivos `resources-<id>/device.xml` ajustam o ícone e a compressão conforme o perfil.
- Para regenerar as fontes, a arte e as máscaras, execute `faces/mare/art/render.sh` com Pillow, GJS, librsvg e Fontconfig. A fonte [Barlow Condensed](https://github.com/google/fonts/tree/main/ofl/barlowcondensed) inclui a [licença OFL](faces/mare/art/OFL.txt).
- Após alterar a lista de modelos, regenere os ajustes por dispositivo com `python3 faces/mare/art/profiles.py` e todos os perfis instalados. Para testar dimensões, traduções e cobertura de pixels, execute `python3 faces/mare/art/check_aod.py`. Os recursos gerados estão no Git.
