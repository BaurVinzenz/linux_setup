"-------------------------------------------------------------------------------
" ui options
"-------------------------------------------------------------------------------
set ruler
set laststatus=2
set number relativenumber
set wildmenu
set wildmode=longest:full,full
set noerrorbells
set title
set background=dark
set cursorline
hi CursorLine   term=none cterm=none ctermfg=none ctermbg=none
hi CursorLineNR term=none cterm=none ctermfg=0    ctermbg=8
hi LineNr       ctermfg=8 ctermbg=0
hi VertSplit    ctermfg=8 ctermbg=0
hi Visual       ctermbg=11
hi ColorColumn  ctermbg=8
nmap <F12> :set invrnu<CR>
call matchadd('ColorColumn', '\%81v', 100)

"-------------------------------------------------------------------------------
" text rendering
"-------------------------------------------------------------------------------
set scrolloff=3
syntax on
hi Normal     ctermfg=15
hi Comment    ctermfg=45
hi Constant   ctermfg=13
hi Identifier ctermfg=64
hi Statement  ctermfg=21
hi PreProc    ctermfg=90
hi Type       ctermfg=10
hi Special    ctermfg=161
hi Delimiter  ctermfg=190
hi Number     ctermfg=9
hi Todo       ctermfg=0 ctermbg=1

"-------------------------------------------------------------------------------
" indentation
"-------------------------------------------------------------------------------
set tabstop=4
set shiftwidth=4
set expandtab
set smarttab
filetype on
augroup file
    autocmd!
    autocmd Filetype cpp            setlocal ts=4 sw=4 expandtab
    autocmd Filetype hpp            setlocal ts=4 sw=4 expandtab
    autocmd Filetype c              setlocal ts=8 sw=8 expandtab
    autocmd Filetype h              setlocal ts=8 sw=8 expandtab
    autocmd FileType make           setlocal noexpandtab tabstop=8 shiftwidth=8 softtabstop=0 list listchars=tab:>-
    autocmd Filetype py             setlocal ts=4 sw=4 expandtab
    autocmd Filetype md             setlocal ts=4 sw=4 expandtab
    autocmd Filetype bashrc         setlocal ts=2 sw=2 expandtab
    autocmd Filetype bash_aliases   setlocal ts=2 sw=2 expandtab
augroup END

"-------------------------------------------------------------------------------
" search
"-------------------------------------------------------------------------------
set hlsearch
set smartcase

"-------------------------------------------------------------------------------
" other
"-------------------------------------------------------------------------------
set history=1000
if &term =~ "xterm"
    "vim variables for terminal cursor escape codes
    "start / exit insert
    let &t_SI.="\e[6 q"  "5=blinking bar, 6=solid bar
    let &t_EI.="\e[1 q"  "1=blinking block
    "start / end termcap mode
    let &t_ti.="\e[1 q"  "1=blinking block
    let &t_te.="\e[0 q"  "0=terminal default
endif

augroup tpp_as_cpp
  autocmd!
  autocmd BufRead,BufNewFile *.tpp set filetype=cpp
augroup END
