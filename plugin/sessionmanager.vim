let s:vim_dir = $HOME . "/.vim"
let s:vim_sdir = s:vim_dir . "/sessions"
function! s:OpenSession()
    let entry = getline('.')
    let entry = matchstr(entry, '^[^ ]\+')  " strip annotations
    let fullpath = s:session_dir . '/' . entry
    if filereadable(fullpath)
        execute 'source' fnameescape(fullpath)
    else
        echohl ErrorMsg
        echo 'Session not found: ' . fullpath
        echohl None
    endif
endfunction

function! s:ListSessions()
    enew
    setlocal buftype=nofile bufhidden=wipe nobuflisted noswapfile
    file [Sessions]

    let s:session_dir = expand('~/.vim/sessions')
    let sessions = readdir(s:session_dir)

    if empty(sessions)
        call setline(1, ['─ No sessions found ─'])
        setlocal nomodifiable
        return
    endif

    " Title and spacing
    call setline(1, ['╭─────── Session Manager ───────╮', ''])

    let display_list = []
    for s in sessions
        let file = s:session_dir . '/' . s
        let pyterm = ''
        if filereadable(file)
            for l in readfile(file)
                if l =~? '^let\s\+PYTERM_pythonEnv\s*='
                    let pyterm = matchstr(l, '=\s*\zs.*')
                    break
                endif
            endfor
        endif
        if pyterm != ''
            call add(display_list, s . '  [pyterm=' . pyterm . ']')
        else
            call add(display_list, s)
        endif
    endfor

    call append(line('$'), display_list)
    call append(line('$'), ['', 'Press <Enter> to open a session'])
    setlocal nomodifiable

    " Move cursor to first session line (line 3)
    call cursor(3, 1)

    " Highlight current line only in this buffer
    setlocal cursorline
    highlight default link CursorLine CursorColumn

    " Highlight title
    syntax match Title /^╭.*╮/
    highlight link Title Identifier

    " Key map
    nnoremap <silent> <buffer> <CR> :call <SID>OpenSession()<CR>
endfunction


command! Mex call <SID>ListSessions()

function! StartSession()
    set sessionoptions+=globals
    let g:session_name = "my_session"
    let session_path = s:vim_sdir . "/Session1.vim"
    execute 'mksession! ' . session_path
endfunction


