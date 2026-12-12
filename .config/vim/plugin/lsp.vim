vim9script

import autoload 'fns.vim'
import autoload 'lsp/buffer.vim'
import autoload 'lsp/lsp.vim'
import autoload 'lsp/util.vim'

def LspSetup()
  g:LspOptionsSet({
    autoPopulateDiags: true,
    definitionFallback: true,
    condensedCompletionMenu: true,
    LspDocumentSymbol: true,
    showSignatureDocs: true,
    showDiagInPopup: true,
    showDiagOnStatusLine: true,
    ultisnipsSupport: true,
    snippetSupport: true,
    popupBorder: true,
    filterCompletionDuplicates: true,
    noNewlineInCompletion: true,
    incrementalSync: true,
    omniComplete: true,
    omniCompleteAllowBare: true,
    useQuickfixForLocations: true,
  })

  g:LspAddServer([
    {
      name: 'vimls-go',
      filetype: ['vim'],
      path: 'vimls',
      initializationOptions: {
        runtimepath: globpath(&runtimepath, '', 0, 1)->filter((_, p) => p !~# '/pack/plugins/start/' || p =~# '/lsp/\?$'),
      },
      processDiagHandler: (diags: list<dict<any>>) => {
        return diags->map((_, diag) => {
          var d = diag->copy()
          d.message = $'{get(diag, 'source', 'vimls')} - {diag.message}'
          return d
        })
      },
    },
    {
      name: 'tsrs',
      filetype: ['javascript', 'typescript', 'javascriptreact', 'typescriptreact'],
      path: 'tsrs',
      args: ['--lsp', '--stdio'],
      rootSearch: ['tsconfig.json', 'jsconfig.json', 'package.json'],
      features: {
        documentFormatting: false,
        documentRangeFormatting: false,
      },
      workspaceConfig: {
        typescript: {
          suggest: {
            autoImports: true,
            includeCompletionsForImportStatements: true,
            paths: true,
          },
          preferences: {
            includePackageJsonAutoImports: 'on',
            importModuleSpecifier: 'non-relative',
            importModuleSpecifierEnding: 'auto',
            quoteStyle: 'single',
          },
        },
        javascript: {
          suggest: {
            autoImports: true,
            includeCompletionsForImportStatements: true,
            paths: true,
          },
          preferences: {
            includePackageJsonAutoImports: 'on',
            importModuleSpecifier: 'non-relative',
            importModuleSpecifierEnding: 'auto',
            quoteStyle: 'single',
          },
        },
      },
      processDiagHandler: (diags: list<dict<any>>) => {
        return diags->map((_, diag) => {
          var d = diag->copy()
          d.message = $'{get(diag, 'source', 'tsrs')} - {diag.message}'
          return d
        })
      },
    },
    {
      name: 'tailwindcss',
      filetype: ['javascript', 'typescript', 'javascriptreact', 'typescriptreact'],
      path: 'tailwindcss-language-server',
      args: ['--stdio'],
    },
    {
      name: 'bash-ls',
      filetype: ['sh'],
      path: 'bash-language-server',
      args: ['start'],
    }
  ])
enddef

aug _lsp_conf
  au!
  au User LspSetup LspSetup()
aug END
