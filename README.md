# CEP Fácil

**Encontre seu endereço em segundos.** Aplicativo Flutter para consultar endereços brasileiros pelo CEP. Digite ou cole os oito dígitos, consulte o ViaCEP e copie o endereço encontrado.

| Identificação acadêmica | |
|---|---|
| Disciplina | Programação para Dispositivos Móveis |
| Professor | Prof. Ms. Raphael Lopes de Souza |
| Atividade | Busca de CEP - Flutter |

O objetivo da atividade é conectar uma interface móvel a um serviço REST, transformando uma resposta JSON em um modelo Dart e apresentando cada estado da operação ao usuário.

## Telas

Capturas reais do CEP Fácil em execução no emulador Android `emulador_android`, com o APK release x86-64 e tela de 412 × 980 pixels. A consulta de `01001-000` retornou Praça da Sé, bairro Sé, São Paulo (SP). A terceira tela mostra a validação ao tocar em **Consultar CEP** com o campo vazio.

<table>
  <thead>
    <tr>
      <th width="33%">Início</th>
      <th width="33%">Consulta concluída</th>
      <th width="33%">Validação de entrada</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td align="center" valign="top"><img src="docs/screenshots/home.png" width="220" alt="Tela inicial com campo de busca"></td>
      <td align="center" valign="top"><img src="docs/screenshots/resultado.png" width="220" alt="Endereço da Praça da Sé retornado pelo ViaCEP"></td>
      <td align="center" valign="top"><img src="docs/screenshots/validacao.png" width="220" alt="Campo vazio com orientação para informar oito dígitos"></td>
    </tr>
  </tbody>
</table>

## Experiência de consulta

- O campo numérico aceita colagem com ou sem hífen e aplica a máscara durante a edição.
- Ao consultar, o resultado anterior sai da tela, o botão indica carregamento e novas submissões ficam bloqueadas até a conclusão.
- O cartão de resultado apresenta CEP, rua, bairro, cidade e UF. Para CEPs sem logradouro, o nome da cidade ocupa o título do cartão.
- A ação de cópia reúne os dados disponíveis em uma única linha e confirma a operação na tela.
- Falhas de conexão, demora na resposta, CEP inexistente e conteúdo inválido recebem mensagens em português.
- O layout Material 3 usa rolagem vertical em telas pequenas e limita a largura de leitura em telas grandes.

## Arquitetura

A View envia o texto ao repositório. O repositório consulta a API e entrega um modelo, que a View usa para construir o cartão de endereço.

| Camada | Responsabilidade |
|---|---|
| Model | O objeto imutável Endereco contém cinco strings. A factory fromJson verifica os tipos, aceita rua e bairro vazios e preserva a acentuação. O getter completo compõe o texto para cópia. |
| Repository | CepRepository recebe um http.Client por injeção. O método consultarCep normaliza a entrada, valida oito dígitos, executa o GET com timeout de 12 segundos e verifica status, JSON e indicador de erro. |
| View | HomeScreen controla entrada, carregamento, falha e resultado. Widgets dedicados renderizam o formulário, a ilustração inicial e o endereço. A tela encerra o cliente HTTP e o controlador de texto ao ser descartada. |

### Organização do projeto

```text
android/                   Projeto Android, Gradle e permissões
  app/src/{debug,main,profile}/
  gradle/wrapper/
docs/screenshots/          home.png, resultado.png, validacao.png
lib/
  main.dart                Inicialização do aplicativo
  models/endereco.dart
  repositories/cep_repository.dart
  screens/home_screen.dart
  theme/app_theme.dart
  widgets/
    cep_input_card.dart
    empty_state.dart
    endereco_result_card.dart
    map_art.dart
test/
  consulta_test.dart
  widget_test.dart
web/                       Inicialização e manifesto web
  icons/
analysis_options.yaml      Regras de análise
pubspec.yaml               Versão e dependências
pubspec.lock               Versões resolvidas
README.md
```

## Integração ViaCEP

A consulta usa HTTPS e dispensa chave. Para reproduzir o exemplo, execute:

```sh
curl https://viacep.com.br/ws/01001000/json/
```

Campos consumidos pelo aplicativo, extraídos da resposta:

```json
{
  "cep": "01001-000",
  "logradouro": "Praça da Sé",
  "bairro": "Sé",
  "localidade": "São Paulo",
  "uf": "SP"
}
```

Um CEP bem formado que não consta na base pode receber HTTP 200 com o campo `erro`. O repositório reconhece tanto o booleano `true` quanto a string `"true"`. A consulta exige acesso à internet. [Documentação do ViaCEP](https://viacep.com.br/)

## Instalação e execução

Ambiente usado no desenvolvimento: Flutter stable 3.47.4, Dart 3.13.3, Material Design 3 e pacote http 1.6.0.

1. Instale Git e o Flutter SDK estável compatível com a restrição Dart do pubspec. Extraia o SDK em um diretório de desenvolvimento e adicione sua pasta bin ao PATH. [Guia de instalação do Flutter](https://docs.flutter.dev/install)
2. Para Android, instale o Android SDK, Platform Tools, Command-line Tools e Android Emulator pelo SDK Manager. Crie um dispositivo virtual no Device Manager e inicialize-o.
3. Execute os comandos abaixo. Revise as licenças e use o diagnóstico para identificar componentes ausentes.

```sh
flutter doctor --android-licenses
flutter doctor -v
git clone https://github.com/leopaulaferreira/busca-cep.git
cd busca-cep
flutter pub get
flutter devices
flutter run
```

Para usar a versão web, execute `flutter run -d chrome`.

### IntelliJ IDEA

Instale ou habilite os plugins Flutter e Dart em **Settings → Plugins**. Abra a pasta que contém o pubspec.yaml e configure o caminho do SDK em **Settings → Languages & Frameworks → Flutter**. No terminal do projeto, rode `flutter pub get`. Selecione o emulador ou Chrome na barra de dispositivos e execute a função main em lib/main.dart pelo ícone verde.

## Verificação

```sh
flutter pub get
dart format .
flutter analyze
flutter test
flutter build apk --debug
```

Os testes usam flutter_test e MockClient para verificar conversão de dados, normalização, método e URL, CEP inválido ou inexistente, HTTP de erro e respostas malformadas. Os testes de widget verificam a máscara e a remoção da mensagem de validação ao completar o CEP em uma tela de 320 pixels lógicos. Também simulam duas consultas consecutivas para conferir a remoção do endereço anterior, o bloqueio do botão durante a espera e sua reativação após uma falha. A suíte pode ser executada offline após instalar as dependências.

Para gerar capturas Android, abra cada estado da interface no emulador e execute `adb exec-out screencap -p > docs/screenshots/home.png`, trocando o nome por resultado.png ou validacao.png conforme a tela.

## Créditos e referências

Dados de endereço fornecidos pelo [ViaCEP](https://viacep.com.br/). Interface construída com [Flutter](https://flutter.dev/) e [Material Design 3](https://m3.material.io/). Requisições realizadas com o [pacote http do Dart](https://pub.dev/packages/http).
