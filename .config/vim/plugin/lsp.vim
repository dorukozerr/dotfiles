vim9script

import autoload 'lsp/buffer.vim'
import autoload 'lsp/util.vim'
import autoload 'fns.vim'

def TagDiags(source: string, diags: list<dict<any>>): list<dict<any>>
  return diags->map((_, diag) => {
    var d = diag->copy()
    d.message = $'{get(diag, 'source', source)} - {diag.message}'
    return d
  })
enddef

def GetOxcBinPath(prg: string): string
  var binp = system('oxcbin ' .. prg .. ' binp')->trim()
  return binp
enddef

def GetOxcArgs(prg: string): list<string>
  var args = system('oxcbin ' .. prg .. ' args')->trim()
  return args->split(' ')
enddef

def OxcReload(fname: string)
  if fname->empty()
    return
  endif

  var params = { changes: [ { uri: util.LspFileToUri(fname), type: 2 } ] }

  var servers: list<dict<any>> = []
  var seen: dict<bool> = {}
  for bnr in range(1, bufnr('$'))
    for lspserver in buffer.BufLspServersGet(bnr)
      if lspserver->empty() || !lspserver.running
        continue
      endif
      var name: string = lspserver.name
      if (name != 'oxlint' && name != 'oxfmt') || seen->has_key(name)
        continue
      endif
      seen[name] = true
      servers->add({server: lspserver, bnr: bnr})
    endfor
  endfor

  for item in servers
    item.server.sendNotification('workspace/didChangeWatchedFiles', params)
  endfor
enddef

def LspSetup()
  g:LspOptionsSet({
    autoComplete: true,
    autoPopulateDiags: true,
    definitionFallback: true,
    condensedCompletionMenu: true,
    LspDocumentSymbol: true,
    showSignatureDocs: true,
    showDiagInPopup: true,
    showDiagWithSign: true,
    showDiagOnStatusLine: true,
    snippetSupport: true,
    vsnipSupport: true,
    popupBorder: true,
    completionTextEdit: false,
    filterCompletionDuplicates: true,
    noNewlineInCompletion: true,
    incrementalSync: true,
    omniComplete: true,
    omniCompleteAllowBare: true,
    useQuickfixForLocations: true,
  })

  g:LspAddServer([
    {
      name: 'vimls',
      filetype: ['vim'],
      initializationOptions: {
        runtimepath: globpath(&runtimepath, '', 0, 1)->filter((_, p) => p !~# '/pack/plugins/start/' || p =~# '/lsp/\?$'),
        vimVersion: printf('%d.%d.%04d', v:versionlong / 1000000, (v:versionlong % 1000000) / 10000, v:versionlong % 10000),
      },
      path: 'vimls',
      args: [],
      processDiagHandler: (diags: list<dict<any>>) => TagDiags('vimls', diags),
    },
    # F!!! my life
    # {
    #   name: 'roslyn',
    #   path: 'roslyn-language-server',
    #   args: [
    #     '--stdio', 
    #     '--autoLoadProjects', 
    #     '--telemetryLevel', 'off',
    #     '--logLevel', 'None'
    #   ],
    #   debug: true,
    #   filetype: ['csharp', 'cs', 'razor', 'cshtml'],
    #   rootSearch: ['*.sln', '*.slnx', '*.csproj'],
    #   processDiagHandler: (diags: list<dict<any>>) => TagDiags('roslyn', diags),
    # },
    {
      name: 'tsrs',
      filetype: ['javascript', 'typescript', 'javascriptreact', 'typescriptreact'],
      path: 'tsrs',
      args: ['--lsp', '--stdio'],
      # initializationOptions: { hostInfo: 'vim' },
      # rootSearch: ['tsconfig.json', 'jsconfig.json', 'package.json'],
      features: {
        documentFormatting: false,
        documentRangeFormatting: false,
        completion: true,
      },
      workspaceConfig: {
        typescript: {
          preferences: {
            includePackageJsonAutoImports: 'on',
            importModuleSpecifier: 'non-relative',
            importModuleSpecifierEnding: 'auto',
          },
        },
      },
      processDiagHandler: (diags: list<dict<any>>) => TagDiags('tsrs', diags),
    },
    {
      name: 'tombi',
      filetype: ['toml'],
      path: 'tombi',
      args: ['lsp'],
    },
    {
      name: 'bash-ls',
      filetype: ['sh'],
      path: 'bash-language-server',
      args: ['start'],
      initializationOptions: { provideFormatter: true }
    },
    {
      name: 'vscode-css-server',
      filetype: ['css'],
      path: 'vscode-css-language-server',
      args: ['--stdio'],
      initializationOptions: { provideFormatter: false }
    },
    {
      name: 'vscode-json-server',
      filetype: ['json', 'jsonc'],
      path: 'vscode-json-language-server',
      args: ['--stdio'],
      initializationOptions: { provideFormatter: false }
    },
    {
      name: 'oxfmt',
      filetype: [ "css", "html", "javascript", "javascriptreact", "json", "json5", "jsonc", "less", "markdown", "mdx", "typescript", "typescriptreact", "yaml", ],
      path: GetOxcBinPath('oxfmt'),
      args: GetOxcArgs('oxfmt'),
      initializationOptions: { provideFormatter: true }
    },
    {
      name: 'oxlint',
      filetype: [ "typescript", "javascript", "typescriptreact", "javascriptreact", ],
      path: GetOxcBinPath('oxlint'),
      args: GetOxcArgs('oxlint'),
    },
  ])

  nnoremap gd          <Cmd>LspGotoDefinition<CR>
  nnoremap <C-W>gd     <Cmd>vert LspGotoDefinition<CR>
  nnoremap gy          <Cmd>LspGotoTypeDef<CR>
  nnoremap gi          <Cmd>LspGotoImpl<CR>
  nnoremap gr          <Cmd>LspShowReferences<CR>
  nnoremap [g          <Cmd>LspDiagPrev<CR>
  nnoremap ]g          <Cmd>LspDiagNext<CR>
  nnoremap K           <Cmd>LspHover<CR>
  nnoremap <leader>rns <Cmd>LspRename<CR>
  nnoremap <leader>a   <Cmd>LspCodeAction<CR>
  xnoremap <leader>a   <Cmd>LspCodeAction<CR>
  nnoremap <leader>qf  <Cmd>LspAutoFix<CR>
enddef

aug _lsp_aus
  au!
  au User LspSetup LspSetup()
  au BufWritePre,FileWritePre *.vim   LspFormat
  au BufWritePre,FileWritePre *.ts    LspFormat
  au BufWritePre,FileWritePre *.tsx   LspFormat
  au BufWritePre,FileWritePre *.json  LspFormat
  au BufWritePre,FileWritePre *.jsonc LspFormat
  au BufWritePre,FileWritePre *.json5 LspFormat
  au BufWritePre,FileWritePre *.js    LspFormat
  au BufWritePre,FileWritePre *.css   LspFormat
  au BufWritePre,FileWritePre *.html  LspFormat
  au BufWritePre,FileWritePre *.md    LspFormat
  au BufWritePre,FileWritePre *.mdx   LspFormat
  au BufWritePre,FileWritePre *.yaml  LspFormat
  au BufWritePre,FileWritePre *.toml  LspFormat
  au BufWritePost vite.config.ts OxcReload(expand('<afile>'))
aug END
