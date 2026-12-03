# nvimdots.dev アーキテクチャと規約

Neovim 0.12 に合わせてフルスクラッチで作り直すための設計資料。
決定事項・規約・未決事項をここに集約する。設計を変えたらこのファイルを更新すること。

## 目的

- 負債の解消ではなく、**設定を把握しやすくするためのリアーキテクト**（フルスクラッチ相当）
- プラグインの数を減らし、0.12 の本体機能を積極的に使う
- `backup/` は引き継がない。「普段使っている操作が抜けていないか」を確かめる**確認リスト**としてだけ使う

## 「把握しやすさ」の優先順位

設計判断で迷ったら、この順で優先する。

1. **影響範囲が閉じている**：1つの機能を消す・差し替えるときに、触るのがその1か所で済む
2. **一目で見渡せる**：目次（`init.lua`）を見れば、何が有効かが分かる
3. **出所をたどれる**：ある設定がどこで行われているかを、すぐに突き止められる
4. **読む量が少ない**：抽象化の層が薄く、標準 API がそのまま見える
5. **実行時に一覧できる**：Neovim の中で設定の全体を表示できる（優先度は低い）

## ディレクトリ構成

```
init.lua                       -- 目次
lua/nvimdots/
  editor.lua                   -- グローバルな options、基本のキーマップ、汎用の autocmd、ターミナル
  ui.lua                       -- colorscheme、statusline、メッセージの表示
  treesitter.lua               -- パーサーの導入、ハイライト、折りたたみ
  lsp.lua                      -- diagnostic、LspAttach、nvim-lspconfig、有効にするサーバーの一覧
  completion.lua               -- 補完とスニペット
  git.lua                      -- gitsigns、コンフリクトの解消
  picker.lua                   -- ピッカー（ファイル・grep・バッファ・診断など）、quickfix
  filer.lua                    -- ファイラー
  motion.lua                   -- ジャンプ、囲み、数値の増減、括弧の補完
  lang/<言語>.lua              -- 言語ごとの標準インデント、その言語専用のプラグイン
  utils/                       -- 副作用を持たない補助関数（例: pack.lua の gh()）
after/lsp/<server>.lua         -- nvim-lspconfig の既定から外れる設定だけを置く
snippets/<ファイルタイプ>.json -- 自作のスニペット（VSCode 形式。blink.cmp が読み込む）
nvim-pack-lock.json            -- vim.pack のロックファイル（commit する）
docs/                          -- 設計資料
backup/                        -- 旧設定（閲覧のみ）
tests/                         -- 言語ごとの動作確認環境（触らない）
```

- 名前空間は `nvimdots`。直下（`lua/ui.lua` など）に置くと、プラグインの Lua モジュールと名前がぶつかる恐れがあるため
- 領域の一覧は今後増減してよい。中身が小さいものは独立させず、近い領域にまとめる（例：quickfix は picker、terminal は editor）。逆に、1つの道具を複数の用途で使うものは、用途の領域に散らさず独立させる（例：ピッカーは finder から picker として独立させた。ピッカーの道具を差し替えるときに、触るのを picker.lua だけにするため）
- AI 関連の領域は作らない

## 置き場所の原則

> **仕組みそのものと、それを使う対象の一覧は領域ファイルに置く。言語に固有のもの（既定から外れる設定）は言語ファイルか `after/lsp` に置く。**

| 何を | どこに |
|---|---|
| 有効にする LSP サーバーの一覧 | `lsp.lua` |
| サーバーごとに既定から外れる設定 | `after/lsp/<server>.lua` |
| treesitter のパーサー（既定で入れるもの） | `treesitter.lua` の `install()` の一覧。それ以外は `:TSInstall` で手で入れる |
| 言語ごとの標準インデント | `lang/<言語>.lua` |
| 言語専用のプラグイン（SchemaStore、nvim-ansible など） | `lang/<言語>.lua` |
| キーマップ | それを使う領域のファイル |

## 規約

### 全般

- **標準 API を直接書く**（`vim.opt`、`vim.keymap.set`、`vim.api.nvim_create_autocmd`、`vim.pack.add`）。自作の宣言形式やカーネルは作らない
- **領域ファイル同士で `require` し合わない**。共有したいものは、副作用を持たない `utils/` に置く
- autocmd には必ず augroup を付ける。名前は `nvimdots.<ファイル>`（例：`nvimdots.lsp`、`nvimdots.lang.go`）

### 書き方

- **option**：`vim.opt` を使う。バッファやウィンドウに局所的なものは `vim.opt_local` を使う。値を読むだけの箇所では `vim.o` を使ってもよい（`vim.opt` で読むには `:get()` が必要なため）
- **グローバル変数**：`vim.g` を使う
- **キーマップ**：`vim.keymap.set` を直接書く。`local map = vim.keymap.set` のような別名は作らない。`grep "vim.keymap.set"` で全キーマップを見つけられる状態を保つため
- **キーマップの右辺**：`"<Cmd>...<CR>"` という文字列は使わず、Lua の関数を渡す
  - `expr = true` で別のキー（`"<C-n>"` など）を返すのはよい
  - 関数を呼ぶ処理とキー入力を出し分けたいときは、`expr` にせず普通の関数マップにし、キーは `vim.api.nvim_feedkeys(vim.keycode("..."), "ni", false)` で送る。`expr` の評価中は textlock がかかり、テキストやカーソルを変える処理を呼べないため。`i` を付けないと、送ったキーが入力待ちのキーより後ろに回って順序が狂う
  - 例外：`<Plug>` のマップを呼び出すときは、再マップを許す `"mi"` にする（`n` だと `<Plug>` のマップが展開されない）
  - プラグインのキーマップが `expr` で登録されている場合（blink.cmp の `keymap` など）は、その中から別のプラグインのカーソルを動かす関数を直接呼べない。そのプラグインが用意している `<Plug>` のマップを `"mi"` で送る（例：blink.cmp の `<Tab>` から neotab.nvim の `<Plug>(neotab-out)`）
- **キーマップの `desc`**：必ず付ける。英語で書き、動詞から始め、先頭だけ大文字にし、末尾にピリオドを付けない。補足は括弧で添える
  - 例：`Search word under cursor`、`Delete char (no yank)`
- **型注釈**：LuaCATS の注釈（`---@type`・`---@param`・`---@return`）は、付けられるところには付ける（emmylua_ls の補完と型チェックを効かせるため）
  - 主な場所：autocmd のコールバックの引数（`---@param args vim.api.keyset.create_autocmd.callback_args`）、自作の関数の引数と戻り値、`any` を返す関数の結果を受ける変数（例：`vim.tbl_get` の結果に `---@type lsp.CompletionItem?`）、設定のテーブル（例：`after/lsp/*.lua` が返すテーブルに `---@type vim.lsp.Config`、`vim.diagnostic.config` に渡すテーブルを変数にする場合は `---@type vim.diagnostic.Opts`）
  - 型の名前は Neovim の runtime（`$VIMRUNTIME/lua/vim/_meta/` など）に定義があるものを使う
  - `---@type` は変数の宣言・代入（`return` を含む）の直前にだけ付けられる。関数呼び出しの文の前に付けると、emmylua_ls が `annotation-usage-error` を出す（例：`vim.diagnostic.config({...})` の直前は不可）
    - 引数の型が API の側で決まっている関数（`vim.diagnostic.config` など）は、注釈がなくてもテーブルの中のフィールドが補完される。注釈を明示したいときは、テーブルを変数に入れてから渡す
- **コメント**：日本語で書く

### init.lua（目次）

- 先頭で `vim.g.mapleader = " "` を設定する。どのファイルを `require` するよりも前に置くこと
- 領域ファイルは1行ずつ `require` を並べる。読み込む順序がそのまま見える
  - 想定する順序：`editor` → `ui` → `treesitter` → `lsp` → `completion` → `git` → `picker` → `filer` → `motion`
- `lang/*.lua` はディレクトリを走査して自動で読み込む

### プラグイン（vim.pack）

- **各ファイルが自分の使うプラグインを `vim.pack.add` する**。ファイルを消せば、そのプラグインの記述も一緒に消える
- **依存プラグインも、使う側がそれぞれ add する**（plenary など）。2回目以降の add は何もしないので害はない。ただし登録されるのは最初の add の内容だけなので、`version` の指定が食い違わないようにする
- `confirm = false` を指定する（各ファイルが add するので、確認画面が何度も出るのを避けるため）
- `version` は例外のときだけ指定する（例：ビルド済みバイナリをリリースのタグから取得する blink.cmp の `1.*`）。それ以外は既定ブランチを追い、ロックファイルで固定する
  - nvim-treesitter は既定のブランチが `main` になったので、指定は不要
- ビルド処理（`:TSUpdate` など）のための `PackChanged` の autocmd は、**同じファイルの中で `vim.pack.add` より前**に書く。後から定義すると、初回インストールのときに実行されない
  - ただし、ビルド済みバイナリを自分で取得するプラグインは、`PackChanged` を使わずに済む（例：blink.cmp は、リリースのタグにいれば自動で取得する。以前使っていた blink.pairs のように、`setup()` の前に毎回 `download()` を呼ぶ方式のものもある）
- 遅延ロードは行わない（いったん保留。必要になったら起動時間を計測してから再検討する）
- 依存の少ないプラグインを優先して選ぶ

### snacks.nvim の使い方

- snacks.nvim を使う領域のファイルは、それぞれ自分で `vim.pack.add` し、使うモジュールの設定を `Snacks.config.<モジュール>` に書き込む。`setup()` は、まだ呼ばれていなければ呼ぶ

  ```lua
  local snacks = require("snacks")
  snacks.config.picker = { enabled = true } -- この領域で使うモジュールだけ
  if not snacks.did_setup then
    snacks.setup()
  end
  ```

- 理由：`Snacks.setup()` は1回しか呼べない（2回目はエラー）。一方、各モジュールが有効になるのは `setup()` の後に各イベント（`BufReadPre`・`UIEnter`・`LspAttach` など）が起きたときで、その時点の `Snacks.config` を見る。そのため、どの領域が先に `setup()` を呼んでも、`init.lua` の読み込み中に書き込まれた設定はすべて間に合う（一時ディレクトリで、bigfile と picker を別々に書き込んで確認済み）
- lazy.nvim の `opts` のマージのような、設定を集めてまとめて渡す層は作らない
- 注意
  - `Snacks.config` への代入は、ソースを読んで分かった仕組みで、公式ドキュメントの案内ではない。更新で動かなくなったら、snacks の `setup` だけを担当するファイルを作る方式に切り替える
  - statuscolumn と image は `setup()` の中でその場で有効かどうかを見るので、最初の `setup()` より前に書き込む必要がある（今は使わない）
  - 呼び出すだけのモジュール（`snacks.terminal` など）は、設定を呼び出し時に渡せる

### プラグインを選ぶ基準

- **体験を優先する**。ただし採用するには、「本体の機能では何が不満なのか」を一文で書けることを条件にする。書けなければ本体の機能を使う
- 選定は領域ごとに別の回で行う。構造が決まっていれば、選定はその領域のファイル1つの中身を決める閉じた作業になる

### キーマップ

- leader は `<Space>`
- 領域のファイルに置き、`desc` を必ず付ける。全体を見るときは `:map` やピッカーを使う
- 衝突を避けるため、leader の後に続く接頭辞を領域ごとに割り当てる（割り当て表は未決。下のたたき台を参照）
- LSP の基本操作には、本体の既定キーマップ（`grn`・`gra`・`grr`・`gri`・`grt`・`K`）を使う

### LSP・整形・リンター

- 設定は nvim-lspconfig の既定に寄せる。`after/lsp/` には既定から外れる設定だけを置く
- 整形とリンターは LSP を優先する。足りないときだけ conform.nvim で補う（none-ls は使わない）
- 使うサーバー：emmylua_ls、tombi、codebook、SchemaStore.nvim を組み合わせた jsonls と yamlls。typos_lsp は使わない
- **`after/lsp/*.lua` では、ファイルの先頭でプラグインを `require` しない**
  - 理由：`vim.lsp.enable()` は、呼ばれた時点で `after/lsp/*.lua` を読み込む（0.12.6 で確認）。一方、`lang/*.lua` は `lsp.lua` より後に読み込まれるので、そこで add するプラグイン（SchemaStore など）はまだ使えない
  - 対策：プラグインを使う処理は `before_init` の中に書き、サーバーが起動するときまで遅らせる

  ```lua
  ---@type vim.lsp.Config
  return {
    before_init = function(_, config)
      config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
        json = { schemas = require("schemastore").json.schemas() },
      })
    end,
  }
  ```
- 1つのファイルタイプを整形するサーバーは1つにする。整形できるサーバーが複数つながる場合は、使わない方の整形機能を `after/lsp` の `on_init` で切る
- emmylua_ls にプラグインのコードを読ませる（`require` の解決・補完・型・定義へのジャンプ）：`.emmyrc.json` の `workspace.library` に、`$VIMRUNTIME` と、vim.pack がプラグインを置く親ディレクトリ（`{env:XDG_DATA_HOME}/nvimdots.dev/site/pack/core/opt`）を書く。プラグインを足しても書き換えは不要
  - リポジトリのコピーで確認済み：`unresolved-require` が 10件から 0件になり、`require("blink.cmp").setup` からプラグインの定義へ飛べて、ホバーに型（`blink.cmp.Config`）が出る
  - lazydev.nvim は使わない。lazydev.nvim は emmylua_ls を認識して `Lua` の節にパスを入れて答えるが、emmylua_ls は `emmylua` の節があると `Lua` の節を無視するので、渡したパスが使われない（lazydev.nvim の issue #141 の指摘どおり。確認済み）
  - クライアント側（`vim.lsp.config` の `settings`）から送った設定も、`.emmyrc.json` があると使われない
  - `.emmyrc.lua` で一覧を動的に作る方法は使えなかった（設定そのものが読み込まれなかった）
  - `XDG_DATA_HOME` が設定されていない環境では展開されないので、その場合はパスを直接書く
  - 自分のモジュール（`require("nvimdots.…")`）は、`workspace.workspaceRoots = { "./lua" }` で解決される（確認済み）
- Lua の整形は emmylua_ls に任せる（stylua は使わない）
  - インデントは `.editorconfig` かバッファの `shiftwidth` に従う（emmylua_ls 0.25.1 で、このリポジトリではスペース2になることを確認）
  - それ以外の書き方（引用符・行の長さなど）を変えるときは、整形器の設定ファイル `.luafmt.toml` で指定する。LSP として整形するときも、このファイルは読まれる（確認済み）
  - 配列のテーブルは、整形すると「1行に収まれば1行、収まらなければ1行に1要素」にまとめ直される。コメントを挟んでも、`prefer_table_layout_from_source` を設定しても、複数の要素を1行に並べた形は保たれない
  - 複数の要素を1行にまとめた形を保ちたいときは、グループごとの配列を並べて `vim.iter({...}):flatten():totable()` で平らにする（1グループが1行のまま保たれることを確認済み）
- 実行ファイルが見つからないサーバーを `vim.lsp.enable()` に渡しても、エラーにはならず読み飛ばされる（0.12.6 で確認）

### treesitter

- nvim-treesitter はパーサーとクエリの導入・更新だけを担う。ハイライト（`vim.treesitter.start`）と折りたたみ（`vim.treesitter.foldexpr`）は本体の機能を使う
- パーサー：既定で入れるものだけを `treesitter.lua` の `install()` に一覧で書く。それ以外は、必要になったときに `:TSInstall <言語>` で手で入れる
  - 全部（`stable` と `unstable` の tier。約310個）は多すぎるので入れない。ファイルを開いたときに自動で入れる処理も、書く手間に見合わないので作らない
  - 手で入れたパーサーはリポジトリに残らない。別のマシンでは入れ直す
- 前提：tree-sitter の CLI（0.26.1 以降）と C コンパイラー
- プラグインを更新したら、入っているパーサーも `:TSUpdate` で更新する必要がある（README で必須とされている）。`PackChanged` の `kind == "update"` で自動で行う
- ハイライトと折りたたみは、`FileType` で `pcall(vim.treesitter.start, buf)` が成功したバッファ（パーサーがあるもの）だけ切り替える
- `indentexpr` は使わない（後回し）

### 補完

- blink.cmp に任せる（v1 系に固定する例外：`version = vim.version.range("1.*")`）。補完の候補の表示、関数の括弧の補完（`auto_brackets`、既定で有効）、シグネチャの表示（`signature.enabled`、blink.cmp では実験的な機能）、スニペット、コマンドラインの補完をまとめて担当させる
  - 移った理由：本体の補完（`'autocomplete'`・`vim.lsp.completion`）でも実用になったが、関数の括弧の補完とシグネチャの表示を自前で書いて保守し続ける必要があったため（いずれも試作して動作は確認した）
- ビルド済みのバイナリ（あいまい検索）は、リリースのタグにいれば自動で取得される。`PackChanged` のフックは不要
- LSP の capabilities は、blink.cmp の `plugin/blink-cmp.lua` が `vim.lsp.config("*", ...)` で設定する。`lsp.lua` では何もしない
- 本体の `'autocomplete'` は有効にしない（blink.cmp のメニューと二重に出るため）
- スニペット：friendly-snippets に加えて、自作のスニペットを VSCode 形式（`snippets/<ファイルタイプ>.json`）でこのリポジトリに置く。blink.cmp の既定の読み込み先（`stdpath("config") .. "/snippets"`）と同じ名前にして、設定を省く
- 補完メニューなどの背景：blink.cmp のハイライトグループ（`BlinkCmpMenu`・`BlinkCmpDoc`・`BlinkCmpSignatureHelp` など）は `Pmenu`・`NormalFloat` を元にしているので、transparent.nvim の `extra_groups` に `Pmenu`・`NormalFloat` を入れれば透明になる（確認済み）
  - `clear_prefix("BlinkCmp")` は使わない。選択中の候補（`BlinkCmpMenuSelection`）やスクロールバーのつまみの背景まで消え、どれを選んでいるか分からなくなるため
- 参考：本体の機能だけで組んでいたときに分かったこと
  - LSP の omnifunc（`vim.lsp.omnifunc`）は非同期で `-2` を返すので、`'complete'` の `o` ソースで `'autocomplete'` に LSP の候補を混ぜることはできない（0.12.6 のソースで確認）
  - 本体の `signature_help` は文字を打つと閉じる（`close_events` の既定に `CursorMovedI` と `InsertCharPre` が入っている）

### インデント

- グローバルの既定値は `editor.lua` に書く（スペース2を想定）
- 言語ごとの標準スタイルは `lang/<言語>.lua` に明示する。プロジェクトの流儀は editorconfig（本体に内蔵）に任せる
- 自動推定のプラグイン（guess-indent など）は使わない
- 参考までに、本体の ftplugin が既定で設定する値は次のとおり（0.12.6 で `nvim --clean` によって確認）
  - go・make：タブ
  - python：スペース4
  - yaml：スペース2
  - lua・json・toml・sh：何も設定しない（グローバルの値に従う）
- nvim-treesitter はインデント幅を管理しない。`indentexpr` が計算するのは「何段インデントするか」だけ

## 対象とする言語

| 区分 | 言語 |
|---|---|
| 重視する | Lua、Go、YAML、JSON、TOML、スペルチェック |
| 最低限（LSP を有効にし、保存時に整形） | TypeScript・JavaScript、Rust、Bash、SQL、C、Docker、Markdown など |

## 未決事項

それぞれの領域を作るときに決める。

| 論点 | 決めるタイミング |
|---|---|
| treesitter の `indentexpr` を使うか（実験的な機能） | 後回し |
| leader の接頭辞の割り当て表 | 領域を作るたびに見直す（下のたたき台は、ピッカーとファイラーを作った時点で、旧設定のキーを優先して一部を変えた） |
| 各領域で使うプラグイン | 領域ごとに別の回で選定 |
| 遅延ロード | 起動時間に問題が出たとき |

### leader の接頭辞のたたき台

| 接頭辞 | 領域 |
|---|---|
| `<leader>b`・`<leader>d` | picker（バッファ・診断）。ファイル・grep は旧設定と同じ `<C-f>`・`<C-g>`・`<C-t>g` |
| `<leader>e` | filer |
| `<leader>g` | git |
| `<leader>l` | lsp（本体の `gr*` にない操作だけ） |
| `<leader>t` | 切り替え系 |
| `<leader><leader>` | motion |

## 着手する順番

1. `init.lua` と `editor.lua`：プラグインなしで起動し、基本操作ができる状態にする。`lua/utils/pack.lua` は `lua/nvimdots/utils/` の下に移す
2. `treesitter.lua`
3. `lsp.lua` と `completion.lua`
4. `lang/*.lua`：重視する言語から作る
5. 残りの領域：プラグインの選定と合わせて、1つずつ作る
6. `backup/` を確認リストとして使い、抜けている操作がないかを確かめる

## 旧設定から分かった負債（同じことを繰り返さないための記録）

- プラグインの spec（`extensions/`）と設定（`configs/`）を別のファイルに分けていたため、1つのプラグインの情報が2か所に散らばっていた
- キーマップが4か所に散らばっていた。`mapleader` の設定も options を書いたファイルの途中にあった
- どこからも参照されない設定ファイル（incline、leap、nvim-ufo、tiny-inline-diagnostic）と、無効のまま残された spec（barbar、lsp_signature）があった
- 本体の機能で済むものをプラグインで補っていた（lspsaga、none-ls など）
- `border = "rounded"` を何か所にも書いていた。0.11 以降は `winborder` で一括して指定できる
