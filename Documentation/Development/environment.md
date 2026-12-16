# Ambiente reproduzível

> Para a versão executável, use a seção Fase 2 ao final. Os inventários iniciais são históricos.

## Auditoria local inicial

Debian GNU/Linux 13 trixie, x86_64, nuvem temporária. /workspace não era um checkout. As pastas reservadas .git e .agents da raiz estavam vazias e somente para leitura. Não havia arquivos de projeto, AGENTS.md, instruções Claude, workflows ou alterações de usuário visíveis. O destino confirmado wagnerromenass-cloud/Codex estava vazio na auditoria inicial, com branch padrão main.

| Item | Observação |
| --- | --- |
| Git, Python e PyYAML | 2.56.1, 3.12.14 e 6.0.3 |
| Godot disponível | godot e godot4 em /usr/local/bin, 4.7.2.stable.official.ed1daf0bf |
| Godot do projeto | Indefinida. Sem project.godot |
| Validação | --check-only disponível com --script. gdlint e gdformat ausentes do PATH |
| Java | Runtime OpenJDK 21.0.13, javac ausente |
| Android | Sem SDK identificado, ANDROID_HOME e ANDROID_SDK_ROOT ausentes. Sem sdkmanager, adb, Gradle ou Build Tools encontrados |
| Exportação | Sem templates localizados ou presets. Sem aparelho Android acessível para teste |

Rede restrita por sandbox e aprovações. Downloads não testados. Nenhuma instalação adicional necessária para a validação documental. Ferramentas de exportação e lint aguardam requisitos de versão. Não assumir persistência de instalações ou do checkout entre sessões.

## Conferência em cada sessão

Na raiz do checkout, confira os comandos individualmente. Ausências indicam pré-requisitos a investigar.

```sh
git status --short --branch
git --version
python3 -V
python3 -c 'import yaml; print(yaml.__version__)'
command -v godot godot4 gdlint gdformat java javac sdkmanager adb gradle
XDG_CACHE_HOME=$(mktemp -d) godot4 --headless --version
godot --help | grep check-only
java -version
javac -version
sdkmanager --list_installed
ls "${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates"
```

O cache temporário evita avisos de escrita do Fontconfig observados na nuvem. Compare versão e hash com os registros do projeto antes de abrir o editor. Consulte [testes](../Testing/strategy.md) para validação futura.

## Provisionamento quando necessário

Em Debian autorizado, use `sudo apt-get install git python3 python3-venv unzip` para utilitários ausentes. Para a auditoria YAML use `python3 -m venv /tmp/godot-tools` e `/tmp/godot-tools/bin/python -m pip install PyYAML==6.0.3`. Para lint, defina GDTOOLKIT_VERSION após verificar suporte à sintaxe da versão alvo e instale com `/tmp/godot-tools/bin/python -m pip install "gdtoolkit==${GDTOOLKIT_VERSION:?}"`.

Para reproduzir o editor observado em Linux x86_64, apenas se compatível, obtenha Godot_v4.7.2-stable_linux.x86_64.zip no [arquivo oficial](https://godotengine.org/download/archive/). Confira o SHA-256 publicado antes de extrair. Use diretório novo e invoque o binário por caminho explícito.

```sh
sha256sum Godot_v4.7.2-stable_linux.x86_64.zip
unzip -n Godot_v4.7.2-stable_linux.x86_64.zip -d "$HOME/tools/godot/4.7.2"
"$HOME/tools/godot/4.7.2/Godot_v4.7.2-stable_linux.x86_64" --headless --version
```

Instale o .tpz correspondente pelo gerenciador de templates da Godot. Para Android consulte o [manual](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html) na versão escolhida. Fixe JDK, API, Build Tools, Command-line Tools e, se necessários, NDK e CMake. Use o JDK indicado pela documentação, por exemplo `sudo apt-get install openjdk-21-jdk` somente se compatível. Obtenha as [ferramentas oficiais Android](https://developer.android.com/studio#command-tools), configure JAVA_HOME, ANDROID_HOME e PATH para o JDK e sdkmanager. Revise licenças com `sdkmanager --licenses`. Com API e BUILD_TOOLS definidos, execute `sdkmanager "platform-tools" "platforms;android-${API:?}" "build-tools;${BUILD_TOOLS:?}"`. Registre revisões instaladas e fixe a imagem de CI por digest. Configure caminhos locais do editor sem versionar credenciais. Esses comandos de instalação são instruções futuras.

## Retomada em outra sessão

Em uma pasta livre, execute os dois primeiros comandos apenas se faltar o checkout. Se o Codex já abriu o repositório, comece pela conferência do remoto. Preserve a branch ativa e o trabalho local.

```sh
git clone --branch development/ecos-fase-2 https://github.com/wagnerromenass-cloud/Codex.git
cd Codex
git remote get-url origin
git status --short --branch
git log -1 --oneline
cat AGENTS.md Documentation/Development/project-status.md
git ls-files AGENTS.md .agents/skills Documentation
```

Confirme proprietário e nome antes de editar. Leia instruções dos subdiretórios afetados. Repita a conferência das ferramentas acima. Para validar os cabeçalhos com PyYAML instalado, execute na raiz do checkout.

```sh
python3 - <<'PY'
from pathlib import Path
import yaml
for name in ("game-architect", "godot-developer", "world-designer", "qa-tester"):
    path = Path(".agents/skills") / name / "SKILL.md"
    start, header, body = path.read_text(encoding="utf-8").split("---", 2)
    fields = yaml.safe_load(header)
    assert not start and body.strip() and fields["name"] == name
    assert isinstance(fields["description"], str) and fields["description"].strip()
    print(name, "OK")
PY
```

## Ecos dos Colossos · auditoria da Fase 1

Base c948479 de wagnerromenass-cloud/Codex, sem project.godot, preset, código, assets ou workflows. Godot 4.7.2.stable.official.ed1daf0bf disponível, sem versão de projeto fixada. Git 2.56.1, Python 3.12.14 e runtime OpenJDK 21.0.13 confirmados. Continuam ausentes do PATH javac, sdkmanager, adb, gradle e gdlint. Sem Build Tools ou templates localizados.

Antes de exportar, aplicar o provisionamento acima e registrar revisão exata de cada pacote, SO de PC, versão de templates e editor e hashes no workflow. Para builds que usam Gradle, conferir wrapper e compatibilidade do JDK. A falta de Gradle global isoladamente não impede usar um wrapper. Validar a instalação em ambiente limpo. Nenhum pacote foi instalado nesta fase.

## Fase 2 · execução e exportação reproduzíveis

Na raiz de development/ecos-fase-2 usar Godot 4.7.2.stable.official.ed1daf0bf. Abrir game/project.godot no editor ou executar `godot --path game`. O código do jogo fica isolado de Documentation. Não há dependências de plugins.

Em Linux x86_64 seguir os downloads e hashes do [workflow](../../.github/workflows/godot.yml) em diretório temporário. Utilizar editor oficial no PATH, Temurin 17.0.16+8, plataforma Android 36 r2, Build Tools 36.0.0, Platform Tools 37.0.3 e template android_debug.apk da Godot 4.7.2. A URL de Platform Tools é móvel. O workflow rejeita alterações de hash. Se mudar, verificar revisão e origem oficial antes de atualizar o hash. Nenhuma chave de publicação é necessária.

```sh
# Defina JAVA_HOME e ANDROID_HOME para as raízes do JDK e do SDK provisionados.
export PATH="$JAVA_HOME/bin:$PATH"
export XDG_CONFIG_HOME="$PWD/.ci-local/config"
export XDG_DATA_HOME="$PWD/.ci-local/data"
export XDG_CACHE_HOME="$PWD/.ci-local/cache"
mkdir -p "$XDG_DATA_HOME/godot/export_templates/4.7.2.stable"
# TEMPLATE_TPZ indica o arquivo oficial já verificado.
unzip -jo "${TEMPLATE_TPZ:?}" templates/android_debug.apk -d "$XDG_DATA_HOME/godot/export_templates/4.7.2.stable"
bash ci/check.sh
bash ci/android.sh
(cd build && sha256sum -c Ecos.apk.sha256)
```

O editor precisa de sockets locais. O primeiro script importa e testa. O segundo ajusta apenas o perfil temporário do editor, exporta e verifica o APK. Preservar a chave temporária fora do repositório para atualizar a mesma instalação de depuração. O CI usa perfil efêmero e publica o APK por 14 dias e logs por 7 dias.

### Instalação de teste

Transferir Ecos.apk para Android ARM64 (API 24 ou superior). Conferir a origem e o SHA-256 da compilação escolhida. Abrir pelo gerenciador de arquivos e, caso necessário, permitir instalação apenas para essa fonte e revogar depois. Alternativa com aparelho de desenvolvimento autorizado — `adb install -r build/Ecos.apk`. O pacote com.wagnerromenass.ecos.fase2 abre diretamente o percurso e dispensa rede.
