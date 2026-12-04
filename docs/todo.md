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
| picker | `picker.lua` | 作業中 | snacks.picker を入れる（コード案はある）。quickfix の強化 |
| filer | `filer.lua` | 作業中 | fyler.nvim を入れる（コード案はある） |
| motion | `motion.lua` | 未着手 | autopairs の選定から |
| lang | `lang/*.lua` | 未着手 | 重視する言語（Lua・Go・YAML・JSON・TOML）から作る |
| after/lsp | `after/lsp/*.lua` | 未着手 | jsonls・yamlls（SchemaStore）から作る |

## プラグインの方針（mini.nvim と snacks.nvim）

プラグインの数を減らすため、次の分担で置き換えていく。

- **基本は mini.nvim**（`nvim-mini/mini.nvim` を1つ入れて、使うモジュールだけ `setup` する）
- **ピッカーなどの大物は snacks.nvim**（`folke/snacks.nvim`）。ピッカーは snacks.picker
- **ファイラーは fyler.nvim**（`FylerOrg/fyler.nvim`）。mini.files・snacks.explorer は使わない
- mini と snacks の両方にある機能は、上の分担に従って片方だけを使う
- add の仕方：mini.nvim も snacks.nvim も、使う側の領域ファイルでそれぞれ `vim.pack.add` する（規約どおり。2回目以降の add は何もしないので害はない。`version` を指定するなら全ファイルで揃える）
- `setup` の仕方
  - mini.nvim：モジュールごとに `require("mini.<モジュール>").setup()` を呼べるので、各モジュールの担当ファイルに書く
  - snacks.nvim：**`Snacks.setup()` は1回しか呼べない**（2回目は「snacks.nvim is already setup」のエラーになって何もしない。`lua/snacks/init.lua` で確認）。使うモジュールの設定は、1回の `setup` にまとめて渡す必要がある
    - [x] 複数の領域で snacks を使うときの `setup` の置き場所：各領域が `Snacks.config.<モジュール>` に自分の設定を書き込み、`setup()` は `did_setup` を見て、まだなら呼ぶ（architecture.md の「snacks.nvim の使い方」）
  - snacks を使う予定の領域：picker（picker・quickfix）、editor（bigfile・terminal）
  - statuscolumn は使わない。目印は `signcolumn = "yes:2"` で、Git と診断を並べて出す

置き換えを検討するもの：

- [x] blink.pairs（＋blink.lib）→ mini.pairs に置き換える（括弧の色分けは元から切っていたので、失うのは構文を理解した判定と、閉じ括弧を後ろへ送る `<C-b>` くらい）
- [ ] 旧設定にあったものを入れるときは、まず mini で代わりになるかを見る
  - mini：ステータスライン（mini.statusline）、キーの案内（mini.clue）、囲み（mini.surround）、ジャンプ（mini.jump2d）、Git の差分の表示（mini.diff・mini.git）、カーソル下の単語（mini.cursorword）、色コード・TODO の強調（mini.hipatterns）、インデントの表示（mini.indentscope）、アイコン（mini.icons）、行末の空白（mini.trailspace）
  - snacks：ピッカー（snacks.picker）、ターミナル（snacks.terminal）、大きなファイル（snacks.bigfile）
- 置き換えないもの（mini にも snacks にも代わりがない、または移行したばかり）：neotab.nvim、modes.nvim、transparent.nvim、catppuccin、blink.cmp、nvim-lspconfig、nvim-treesitter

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
- [x] ステータスラインを選ぶ：mini.statusline（旧設定は lualine）
  - 中身は `content.active` に渡す関数で組み立てる（mini.statusline には、表で並べ方を書く設定がないため）。`laststatus = 3` なので `content.inactive` は使われず、設定しない
  - 表示する内容は旧設定に揃える：モード（マクロの記録中は `(recording @q)`）、Git ブランチ・診断、ファイル名（`%f%m%r` で常に相対パス）、入力中のキー（`showcmdloc = "statusline"` と `%S`）、ファイルの情報、ファイル内の位置の割合（`%3p%%`）
  - 区画の境目の半円（旧設定の区切り文字）は付けない
  - 透明化：土台の `StatusLine` だけを透明にする。モードなどの区画の色は残す
- [ ] ステータスラインで、`MiniStatusline.xxx`（グローバル変数）ではなく `require("mini.statusline")` の戻り値を使う（emmylua_ls の undefined global の警告を避けるため。`MiniIcons` も同様）
- [ ] 起動して確かめる：`qq` でマクロの記録中の表示が出るか、`d` や `2` を押したときに入力中のキーが出るか
- [ ] 検索の件数をバッファの中に出すか（候補：nvim-hlslens〔旧設定で使っていた〕／自分で書く）。ステータスラインからは検索の件数を外した
- [ ] catppuccin の配色のキャッシュは、プラグインを増減しても作り直されない。`PackChanged` で `require("catppuccin").compile()` を呼ぶ autocmd を `ui.lua` に入れる（コード案はある）
- [ ] transparent.nvim の `extra_groups` に `BlinkCmpMenuBorder`・`BlinkCmpScrollBarGutter` を足す（catppuccin が補完メニューの枠線に背景色を付けている）
- [x] modes.nvim は `set_cursor = false` にする（既知の問題の回避）
  - 症状：snacks.picker の live grep で1文字目を打つと、カーソルが1つ左に戻る（`1234567` と打つと `2345671` になる）。旧設定の telescope でも起きていた
  - 原因：modes.nvim が `WinLeave` のたびにカーソルの表示をリセットし、ステータスラインを描き直す処理（`disable_managed_ui`）。これが、ピッカーの入力欄の描き直しと重なると起きる。この処理は `set_cursor = true` のときだけ動く
  - 同じ症状の報告：[snacks.nvim の issue #2810](https://github.com/folke/snacks.nvim/issues/2810)。モードで色を変えるプラグイン（modicator.nvim）や、`vim.treesitter.start` がきっかけになった例がある。snacks.nvim 側では修正されずに閉じられている（not planned）
  - `set_cursor = false` にしても、カーソル行の色付けは残る。失うのは、カーソルそのものの色がモードで変わる機能だけ
  - 再発したら：snacks.picker の入力欄だけ `virtualedit = "all"` にする（`snacks.config.picker.win.input.wo`）。issue で報告されている回避策
  - モードで画面を描き直すプラグインや、入力欄のバッファに働く autocmd を新しく入れるときは、この症状が出ないか確かめる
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
- [x] emmylua_ls：`.emmyrc.json` の `workspaceRoots` で `require("nvimdots.…")` が解決されるか確かめる（解決される）
- [ ] emmylua_ls：`.emmyrc.json` の `workspace.library` に `{env:XDG_DATA_HOME}/nvimdots.dev/site/pack/core/opt` を足す（プラグインの `unresolved-require` を消す。lazydev.nvim は効かないので使わない）
  - [ ] 足した後、emmylua_ls が警告を出しそろえるまでの時間が気にならないか確かめる（重ければ、各プラグインの `lua/` を並べる形に切り替える）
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

## picker

- [x] ピッカーの選定：snacks.picker（旧設定は telescope と拡張3つ。grep への引数の受け渡しは `foo -- -g *.lua` の形でできる）
- [ ] snacks.picker を入れる（`picker.lua`）
  - キー：`<C-f>` ファイル、`<C-g>` live grep、`<C-t>g` カーソル下の単語で grep（旧設定と同じ）、`<leader>b` バッファ、`<leader>d` 診断
  - 外部コマンドの rg と fd を使う（どちらも入っている）
- [ ] quickfix の強化（旧設定は nvim-bqf、quicker.nvim。snacks.picker の qflist・loclist で足りるかを見る）
- [ ] 起動して確かめる：各ピッカー、`vim.ui.select`（コードアクションの選択など）が snacks.picker で出るか

## filer

- [x] ファイラーの選定：fyler.nvim（旧設定は oil.nvim）
- [ ] fyler.nvim を入れる（`filer.lua`）
  - 浮動ウィンドウで開く（`kind = "floating"`、枠線は rounded）、隠しファイルも出す（`hidden_items.switches = {}`）、ファイラーで開いたディレクトリを作業ディレクトリにしない（`follow_root_dir = false`）、アイコンは mini.icons
  - キー：`<leader>e`（`:Fyler` でも開く）。中では `q` で閉じる、`-` で親へ、`g.` で隠しファイルの表示を切り替える
- [ ] 起動して確かめる：開く・閉じる、ファイルの作成・名前の変更・削除が反映されるか


## motion

- [x] autopairs の選定：mini.pairs（最初は blink.pairs にしたが、プラグインを減らすため置き換えた。コマンドラインでも閉じる：`modes.command = true`）
  - 対応する括弧の強調は、本体の matchparen に戻す（blink.pairs のときに入れた `vim.g.loaded_matchparen = 1` を消す）
  - blink.cmp の `<CR>` はバッファ単位のマップなので、mini.pairs のグローバルな `<CR>` より優先される。候補を選んでいなければ、blink.cmp の `fallback` から mini.pairs の `<CR>` が呼ばれる
- [ ] 設定から外した blink.pairs・blink.lib を、`:lua vim.pack.del({ "blink.pairs", "blink.lib" })` でディスクとロックファイルから消す
- [x] tabout の選定：neotab.nvim（treesitter を使わないので、パーサーの有無に左右されない）。`<Tab>` は blink.cmp が持ち、`<Plug>(neotab-out)` を最後の手段として呼ぶ
- [ ] mini.pairs・neotab.nvim を起動して確かめる：括弧の補完、`<CR>` で候補の確定と括弧の中の改行が両立するか、`<Tab>` で括弧の外へ抜けるか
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
