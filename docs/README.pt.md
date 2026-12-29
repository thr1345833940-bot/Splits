<div align="center">

<img src="media/icon.png" alt="Ícone do Splits" width="104" height="104" />

# Splits

**Um monitor ultrawide, 2 a 4 telas independentes no macOS. PbP por software com um único cabo.**

<p>
  <a href="../README.md">English</a> ·
  <a href="README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a> ·
  <strong>Português</strong>
</p>

<p>
  <a href="https://thr1345833940-bot.github.io/Splits/?lang=pt"><strong>Página do projeto</strong></a> ·
  <a href="#recursos">Recursos</a> ·
  <a href="#instalação">Instalação</a> ·
  <a href="#como-funciona">Como funciona</a> ·
  <a href="#privacidade">Privacidade</a> ·
  <a href="#créditos-e-licença">Créditos e licença</a>
</p>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="media/hero-dark.png" />
  <source media="(prefers-color-scheme: light)" srcset="media/hero-light.png" />
  <img src="media/hero-dark.png" alt="Janela de ajustes do Splits" width="72%" />
</picture>

</div>

---

Splits é um app leve de barra de menus para macOS que divide um monitor externo em **2 a 4 telas realmente independentes**, cada uma com sua própria barra de menus, espaço de tela cheia e Mission Control—ideal para monitores ultrawide (como 34" 3440×1440) com um único cabo, altas taxas de atualização e proporções flexíveis.

Este repositório evolui a partir de [`YassineBenZriouil/Splits`](https://github.com/YassineBenZriouil/Splits) (derivado originalmente de [`eduardoworrel/telas`](https://github.com/eduardoworrel/telas)), trazendo melhorias de concorrência, fluxo de confirmação ao aplicar alterações, linha divisória configurável, papéis de parede estendidos ou individuais e interface em 5 idiomas.

## Recursos

### Divisão e fluxo "Prévia → Aplicar"
- **2 a 4 telas independentes**, lado a lado ou empilhadas (Automático escolhe conforme a orientação).
- **Aplicação explícita**: arraste divisores (com encaixe em ½, ⅓ e ¼) e ajuste layout, qualidade, linha divisória ou papel de parede sem redividir a cada clique; tudo entra em vigor de uma só vez ao clicar em **Aplicar** (ou **Reverter** para desfazer).
- **Taxas de atualização**: acompanhe o monitor (testado a **165 Hz** no AW3423DWF) ou limite a **120 Hz / 100 Hz / 60 Hz / 30 Hz**.
- **Texto nítido (HiDPI)**: renderização opcional em 2x.

### Linha divisória
- Desenha uma linha limpa entre partes adjacentes (acima do vídeo e abaixo do cursor).
- Personalize **largura (1–12 px)**, **opacidade (5%–100%)** e **cor (Clara / Escura)** com prévia em tempo real.
- Atualiza **instantaneamente sem redividir** as telas nem mover janelas.

### Papel de parede
- **Sistema**: mantém os papéis de parede do macOS intocados.
- **Estender**: escolhe uma única imagem e recorta perfeitamente cada parte na proporção atual (com orientação EXIF e suporte a HiDPI).
- **Individual**: define uma imagem separada para cada tela dividida.
- As imagens selecionadas ficam em cache no Application Support e são aplicadas ao vivo.

### Estabilidade e desempenho
- **Thread dedicada para o cursor**: o `CGEvent` tap roda em uma thread `.userInteractive` própria com geometria em cache, evitando travamentos do ponteiro.
- **Fila de Acessibilidade em segundo plano**: varreduras, tela cheia e salvamento de recuperação fora da main thread.
- **Coalescência de quadros**: evita acúmulo de frames em altas taxas de atualização.
- **Operações canceláveis**: `⌃⌥⌘J` cancela imediatamente qualquer divisão/captura em andamento sem vazar streams.
- **Tolerância de desconexão configurável**: 30 s, 2 min, 5 min ou 10 min (útil para standby e pixel refresh de monitores OLED).
- **Swift 6 estrito**: compilado com `-swift-version 6`, 0 erros e 0 avisos.

### Interface multilíngue
Segue o idioma do macOS ou troca instantaneamente em **Ajustes → Comportamento**:
- **Português** · **English** · **简体中文** · **繁體中文** · **日本語**

## Instalação

```sh
git clone https://github.com/thr1345833940-bot/Splits.git
cd Splits
./build.sh --install
```

Na primeira execução, conceda **Acessibilidade** e **Gravação de Tela** (na lista superior *Gravação de Tela e Áudio do Sistema*) e clique em **Reabrir o Splits**. Para manter as permissões entre recompilações, crie um certificado local chamado **`Splits Local Signing`** nas chaves de início de sessão conforme documentado no [README em inglês](../README.md#keep-permissions-across-rebuilds-recommended).

## Como funciona

1. **Monitores virtuais (`CGVirtualDisplay`)**: cria um monitor virtual por parte.
2. **Vídeo ao vivo (`ScreenCaptureKit`)**: transmite cada tela virtual para uma janela sem bordas sobre a região correspondente do monitor físico.
3. **Roteamento do cursor (`CGEvent` tap)**: mantém velocidade nativa dentro de cada parte em thread dedicada e faz a transição nas bordas.
4. **Janelas (`Accessibility`)**: preserva posições, janelas maximizadas e apps em tela cheia.

**Atalho de emergência**: pressione **`⌃⌥⌘J`** a qualquer momento para juntar tudo imediatamente.

## Privacidade

Splits não possui **nenhum código de rede**. Nada sai do seu Mac; o log local (`~/Library/Logs/Splits/splits.log`) nunca registra títulos de janelas nem conteúdo da tela.

## Créditos e licença

Licenciado sob a [Licença MIT](../LICENSE).

- Conceito original e protótipo: [Eduardo Worrel (`eduardoworrel/telas`)](https://github.com/eduardoworrel/telas)
- Base upstream do Splits: [Yassine Ben Zriouil (`YassineBenZriouil/Splits`)](https://github.com/YassineBenZriouil/Splits)
