# Pixel Crawler — gerar os APKs pelo GitHub

Este repositório gera **dois APKs** (Pixel Crawler Defesa e Pixel Crawler Arena) automaticamente no GitHub Actions.
Você não precisa instalar nada no computador nem no celular.

## O que tem aqui

| Arquivo | Para que serve |
|---|---|
| `defesa.html` / `arena.html` | Os dois jogos (o Defesa é a versão v9 nova) |
| `defesa.png` / `arena.png` | Ícones dos apps |
| `debug.keystore` | Chave de assinatura fixa. Com ela, cada APK novo **atualiza** o anterior sem precisar desinstalar (e sem perder o save) |
| `customize.sh` | Ajusta o app: tela cheia, sempre na horizontal, tela não apaga, ícone, versão |
| `.github/workflows/build-apk.yml` | A receita que o GitHub executa para montar os APKs |

## Passo a passo (pelo computador — o mais fácil)

1. Crie uma conta em github.com (se ainda não tiver) e clique em **New repository**.
   Nome: `pixel-crawler`. Marque **Private** (recomendado, veja "Segurança" abaixo). Crie.
2. Descompacte o `pixel-crawler-apk.zip`. **Ative "mostrar arquivos ocultos"**, porque existe a pasta `.github`.
3. Na página do repositório: **Add file → Upload files**. Arraste **todo o conteúdo** da pasta (inclusive a pasta `.github`).
   Clique em **Commit changes**.
4. Abra a aba **Actions**. O build começa sozinho ("Gerar APKs"). Leva uns 5 a 10 minutos.
   Se a aba pedir, clique em **"I understand my workflows, go ahead and enable them"**.
5. Quando ficar com ✔ verde, clique na execução e role até **Artifacts**:
   `apk-defesa` e `apk-arena`. Baixe, descompacte o .zip e você terá o `.apk` de cada jogo.

## Pelo celular (sem computador)

O site do GitHub no celular não envia pastas, então faça assim (use "Versão para computador" no navegador):

1. Crie o repositório como no passo 1 acima.
2. **Add file → Create new file**. No campo do nome digite exatamente `.github/workflows/build-apk.yml`
   (as barras criam as pastas), cole o conteúdo do arquivo `build-apk.yml` e clique em **Commit changes**.
3. **Add file → Upload files** e envie os 7 arquivos soltos: `defesa.html`, `arena.html`, `defesa.png`, `arena.png`,
   `debug.keystore`, `customize.sh`, `LEIA-ME.md`. Commit.
4. Siga a partir do passo 4 acima. O build roda a cada envio.

## Instalar no Android

1. Passe o `.apk` para o celular (ou baixe direto nele).
2. Toque no arquivo. Se o Android perguntar, permita **"Instalar apps desconhecidos"** para o app que você usou (Chrome, Arquivos…).
3. Instale e abra. O jogo abre em tela cheia, na horizontal.

## Atualizar o jogo depois

Troque o `defesa.html` (ou `arena.html`) no repositório (**Add file → Upload files**, mesmo nome, substitui) e faça commit.
O GitHub gera APKs novos; instale por cima — **o progresso salvo é mantido** (tem que ser sempre a mesma chave `debug.keystore`).

## Opcional: link fixo de download (Release)

Em **Releases → Create a new release**, crie uma tag chamada `v1` e publique. Os dois APKs aparecem anexados à release,
com link direto para baixar, sem precisar do .zip dos Artifacts.

## Observações importantes

- **Internet:** o Defesa funciona 100% offline (só as fontes do Google Fonts caem para uma fonte padrão se estiver sem internet).
  O Arena precisa de internet para login, ranking e nuvem; o app já embute a biblioteca do ranking quando o build consegue baixá-la.
- **Segurança:** o `debug.keystore` é uma chave de uso pessoal. Se o repositório for público, qualquer pessoa pode assinar um app
  como se fosse seu. Deixe o repositório **Private**. Isto serve para instalar no seu celular e de amigos; **não serve para publicar na Play Store**
  (para a Play Store é preciso um AAB assinado com chave própria — posso preparar se quiser).
- **O save é por app:** cada APK guarda o progresso dentro dele. Se desinstalar o app, o save local some.
  (O progresso do navegador não é transferido para o app.)
- **Se o build falhar:** abra a execução em Actions, clique no passo com ✖ vermelho, copie as últimas ~40 linhas do log e me mande.
