# TODO

領域ごとの残作業をまとめたもの。設計と規約は [architecture.md](architecture.md) を参照。
終わったものは `[x]` にする。決定事項が出たら architecture.md にも反映すること。

状態の凡例：**未着手**／**作業中**／**完了**

## 全体

| 領域 | ファイル | 状態 | 次にやること |
|---|---|---|---|
| 目次 | `init.lua` | 作業中 | `lang/*` の自動読み込みを足す。`ui` 以降の `require` を順に有効にする |
| editor | `editor.lua` | 未着手 | options・キーマップ・autocmd を書く（コード案はある） |
| ui | `ui.lua` | 未着手 | カラースキームを決めて書く（コード案はある） |
| treesitter | `treesitter.lua` | 作業中 | ハイライトと折りたたみの autocmd を書く |
| lsp | `lsp.lua` | 作業中 | 下の残作業を参照 |
| completion | `completion.lua` | 作業中 | 下の残作業を参照 |
| git | `git.lua` | 未着手 | プラグインの選定 |
| finder | `finder.lua` | 未着手 | プラグインの選定、leader の接頭辞の割り当て |
| motion | `motion.lua` | 未着手 | autopairs の選定から |
| lang | `lang/*.lua` | 未着手 | 重視する言語（Lua・Go・YAML・JSON・TOML）から作る |
| after/lsp | `after/lsp/*.lua` | 未着手 | jsonls・yamlls（SchemaStore）から作る |

## editor

- [ ] options・基本のキーマップ・汎用の autocmd を書く（旧設定から移すもの：行番号、インデントのグローバル既定値、分割の方向、`inccommand`、クリップボード、`fileencodings`、`updatetime`、`list` と `listchars`）
- [ ] 保存時に存在しないディレクトリを作る autocmd（mkdir.nvim の代わり）
- [ ] 保存時に行末の空白を消す autocmd（vim-better-whitespace の代わり。`:w!` では消さない）
- [ ] 好みで決める：`shada` を旧設定の値にするか、`mouse` を `"a"` にするか、ヤンクの強調（`vim.hl.on_yank`）を入れるか、`*` で検索履歴に積むか、行末の空白を消さないファイルタイプ
- [ ] ターミナル（旧設定は toggleterm）をどうするか
- [x] 挿入モードの `<C-c>` を `<Esc>` にマップする（`<C-c>` で抜けると `InsertLeave` が発火せず、挿入中に届いた診断が描画されないままになるため）
- [x] 行番号（`number`・`relativenumber`）と目印の列（`signcolumn = "yes"`）

## ui

- [ ] カラースキームを決める（候補：catppuccin、本体の既定）
- [ ] 背景の透明化を `ColorScheme` の autocmd で行う（nvim-transparent の代わり）
- [ ] `winborder` と `pumborder` を `"rounded"` にする
- [ ] `laststatus = 3`、`fillchars` の `eob`
- [ ] ステータスラインを選ぶ（旧設定は lualine）。透明化の対象に含めるかも決める
- [ ] メッセージの表示を 0.12 の ui2（実験的な機能）にする：`require("vim._core.ui2").enable({ msg = { targets = "msg" } })` を `vim.pack.add` の直後に置く。`cmdheight = 0` なので、メッセージは右下の浮動ウィンドウに出す。noice.nvim は使わない
- [x] 補完メニューの背景を消す：`extra_groups` の `Pmenu`・`NormalFloat` で消えている（`clear_prefix("BlinkCmp")` は選択中の候補の色まで消えるので使わない）
- [ ] そのほか旧設定にあったもの：gitsigns 以外の装飾（hlchunk、nvim-scrollbar、modes.nvim、smear-cursor、winbar など）を残すか

## treesitter

- [x] パーサーの導入方法を決める：既定のものは `install()` の一覧、それ以外は `:TSInstall` で手で入れる
- [x] nvim-treesitter の導入と、`:TSUpdate` の `PackChanged` フック（`version` の指定は不要になった）
- [ ] ハイライトの開始（`FileType` で `vim.treesitter.start`）
- [ ] 折りたたみを `ui` ではなくここに書く。旧設定は `foldmethod = "indent"` で treesitter の `foldexpr` が効いていなかったので、`foldmethod = "expr"` にする
- [ ] `indentexpr` を使うか（後回し。使うなら Lua と JSON から）
- [ ] treesitter-context を残すか

## lsp

- [ ] `vim.diagnostic.config` の直前の `---@type vim.diagnostic.Opts` を消すか、テーブルを変数に入れてから渡す（`annotation-usage-error` が出ている）
- [ ] `vim.diagnostic.config` に `jump.on_jump` を足し、`[d`・`]d` でポップアップを出す（コード案はある）
- [ ] 型注釈を足す（`format` と `BufWritePre` のコールバックの引数）
- [ ] `vim.lsp.enable` に jsonls・yamlls・tombi を足す（今は JSON・YAML・TOML が整形も診断もされない）
- [ ] tombi をインストールする（mise のレジストリに `aqua:tombi-toml/tombi` がある）
- [ ] 最低限の対応にとどめる言語のサーバーを足す（TypeScript、Rust、Bash、SQL、C、Docker、Markdown など）
- [ ] emmylua_ls：`.emmyrc.json` に `"completion": { "callSnippet": true }` を書くと、関数の引数のスニペットが返るか試す
- [x] emmylua_ls：`.luafmt.toml` が LSP の整形に効くか試す（効く。整形の好みを変えたくなったら `.luafmt.toml` に書く）
- [ ] emmylua_ls：`.emmyrc.json` の `workspaceRoots` で `require("nvimdots.…")` が解決されるか確かめる
- [ ] Go：保存時に import を整理するか（gopls の `source.organizeImports`）

## completion

- [ ] `completion.lua` を blink.cmp で書き直す（コード案はある。`version = vim.version.range("1.*")`、friendly-snippets も add する）
  - [x] 本体補完の設定を消す：`completeopt`・`autocomplete`・`complete`、`LspAttach` の処理、`feed` と `<Tab>`・`<S-Tab>`・`<CR>` のキーマップ（特に `autocomplete = true` は必ず消す）
  - [ ] キーマップ：`preset = "enter"` に、`<Tab>`・`<S-Tab>` で候補の移動とスニペットの移動を足す
  - [x] `completion.trigger.show_on_backspace_in_keyword = true`（文字を消したときにも補完を出す）
  - [x] `signature = { enabled = true }`
  - [x] コマンドラインの補完を blink.cmp で行う：`cmdline.completion.menu.auto_show = true`
- [x] `snippet/` を `snippets/` に改名する（blink.cmp の既定の読み込み先に合わせる）
- [ ] 起動して確かめる：`:checkhealth blink.cmp`（バイナリが取得できているか）、関数の括弧、シグネチャ、コマンドラインの補完、ui2 との組み合わせ
- [ ] 好みで決める：選んだ候補の説明を自動で表示するか（`completion.documentation.auto_show`。emmylua_ls は説明が長い）

## git

- [ ] プラグインの選定（旧設定は gitsigns、conflict-marker.vim）
- [ ] キーマップを `<leader>g` の下に置く

## finder

- [ ] ピッカーの選定（旧設定は telescope と拡張3つ。候補：snacks.picker、fzf-lua など）
- [ ] ファイラーの選定（旧設定は oil.nvim）
- [ ] quickfix の強化（旧設定は nvim-bqf、quicker.nvim）
- [ ] leader の接頭辞の割り当て表を確定させる（たたき台は architecture.md）
- [ ] 旧設定の `<C-F>`・`<C-G>`・`<Space>b` を残すか

## motion

- [ ] autopairs の選定（候補：blink.pairs〔おすすめ。バイナリの取得に `PackChanged` フックと `version` の指定が必要〕、nvim-autopairs、mini.pairs）
- [ ] ジャンプ（旧設定は flash.nvim）、囲み（nvim-surround）、数値の増減（dial.nvim）、f/t の強調（eyeliner）を残すか
- [ ] 本体の `'autocomplete'` を止めているバッファで、autopairs が補完の確定と衝突しないか確かめる

## lang

- [ ] `lang/lua.lua`：スペース2
- [ ] `lang/go.lua`：タブ（幅4）
- [ ] `lang/yaml.lua`：スペース2、SchemaStore の add
- [ ] `lang/json.lua`：スペース2、SchemaStore の add
- [ ] `lang/toml.lua`：スペース2
- [ ] `lang/sql.lua`：`vim.g.ftplugin_sql_omni_key = "<C-J>"`（旧設定から移す）
- [ ] 言語専用のプラグイン：nvim-ansible、yaml-schema-detect を残すか

## after/lsp

- [ ] `jsonls.lua`・`yamlls.lua`：SchemaStore を `before_init` の中で `require` する（コード案はある）
- [ ] `gopls.lua`：必要なら設定を足す（`usePlaceholders`、`gofumpt` など）

## 仕上げ

- [ ] `backup/` を確認リストとして使い、手が覚えている操作に抜けがないか確かめる
  - [ ] `backup/lua/core/keymaps.lua` と `options.lua` のキーマップ
  - [ ] 旧設定にあったが、まだ置き場所の決まっていないプラグイン：which-key、trouble、todo-comments、vim-illuminate、nvim-highlight-colors、render-markdown、screenkey、stay-centered、bigfile、capture.vim、vimdoc-ja、vim-startuptime
- [ ] README を更新する（旧 README は lazy.nvim 前提で、Dotfyle が自動生成したもの）
- [ ] 起動時間を計測する（目安として、遅延ロードを入れるかの判断材料にする）
- [ ] `backup/` を消す
