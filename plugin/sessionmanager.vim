let s:vim_dir = $HOME . "/.vim"
let s:vim_sdir = s:vim_dir . "/sessions"

function! s:FindSessionEnv(file)
    if filereadable(a:file)
        for l in readfile(a:file)
            if l =~? '^let\s\+PYTERM_pythonEnv\s*='
                return matchstr(l, '=\s*\zs.*')
            endif
        endfor
    endif
    return ""
endfunction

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

function! s:DeleteSession()
    let entry = getline('.')
    let entry = matchstr(entry, '^[^ ]\+')  " strip annotations
    let fullpath = s:session_dir . '/' . entry

    if filereadable(fullpath)
        let confirm = confirm("Delete session '" . entry . "'?", "&Yes\n&No", 1)
        if confirm == 1
            call delete(fullpath)
            " Refresh session list
            silent! call <SID>ListSessions()
        else
            echo "Cancelled."
        endif
    else
        echohl ErrorMsg
        echo "Session not found: " . fullpath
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
        let pyterm = s:FindSessionEnv(file)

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
    nnoremap <silent> <buffer> d :call <SID>DeleteSession()<CR>
endfunction


command! Mex call <SID>ListSessions()

function! StartSession(session_name='')
    if empty(a:session_name) && !empty(v:this_session)
        execute 'mksession!' fnameescape(v:this_session)
        echo 'Session saved to: ' . v:this_session 
        return
    endif
    set sessionoptions+=globals
    let g:manager_active = 1
    if empty(a:session_name)
        " auto-generate numbered session name
        let counter = 1
        while filereadable(s:vim_sdir . '/Session' . counter . '.vim')
            let counter += 1
        endwhile
        let session_path = s:vim_sdir . '/Session' . counter . '.vim'
    else
        let session_path = s:vim_sdir . '/' . a:session_name . '.vim'
    endif

    call mkdir(s:vim_sdir, 'p')
    execute 'mksession!' fnameescape(session_path)
    echo 'Session saved to: ' . session_path
endfunction

function! StopSession()
    let g:manager_active = 1
endfunction

command! -nargs=? Manage call StartSession(<f-args>)
