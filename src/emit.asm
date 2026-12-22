section .data
    out_path db "build/out.asm", 0
    chunk_a db `section .data\n    nl db 10\n`
            db `    bold_on db 27, "[1m"\n` 
            db `    bold_off db 27, "[0m"\n`
            db `    love_msg db "i love you too <333"\n`
            db `    love_msg_len equ $ - love_msg\n` 
            db `    what_msg db "WHAT!?"\n` 
            db `    what_msg_len equ $ - what_msg\n`
    chunk_a_len equ $ - chunk_a 
    chunk_b db `section .text\n`
            db `    global _start\n`
            db `rt_print:\n`
            db `    mov rax, 1\n`
            db `    mov rdi, 1\n`
            db `    syscall\n` 
            db `    mov rax, 1\n` 
            db `    mov rdi, 1\n`
            db `    mov rsi, nl\n`
            db `    mov rdx, 1\n`
            db `    syscall\n`
            db `    ret\n`
            db `rt_print_bold:\n`
            db `    push rsi\n` 
            db `    push rdx\n` 
            db `    mov rax, 1\n` 
            db `    mov rdi, 1\n` 
            db `    mov rsi, bold_on\n` 
            db `    mov rdx, 4\n` 
            db `    syscall\n` 
            db `    pop rdx\n` 
            db `    pop rsi\n` 
            db `    call rt_print\n`
            db `    mov rax, 1\n` 
            db `    mov rdi, 1\n` 
            db `    mov rsi, bold_off\n` 
            db `    mov rdx, 4\n` 
            db `    syscall\n` 
            db `    ret\n` 
            db `_start:\n` 
    chunk_b_len equ $ - chunk_b 
    chunk_c db `    mov rax, 60\n`
            db `    mov rdi, 0\n`
            db `    syscall\n`
    chunk_c_len equ $ - chunk_c  
    s_msg   db "    msg_"
    s_msg_len equ $ - s_msg 
    db_msg  db " db "
    db_msg_len equ $ - db_msg
    s_close db 10 
    s_close_len equ $ - s_close
    s_comma db ","
    s_comma_len equ $ - s_comma 
    s_len   db "_len equ $ - msg_"
    s_len_len   equ $ - s_len
    s_nl db 10 
    s_rsi db "    mov rsi, msg_"
    s_rsi_len equ $ - s_rsi 
    s_rdx db "    mov rdx, msg_"
    s_rdx_len equ $ - s_rdx 
    s_len2 db "_len", 10
    s_len2_len equ $ - s_len2 
    s_call db "    call rt_print", 10 
    s_call_len equ $ - s_call 
    s_call_bold db "    call rt_print_bold", 10 
    s_call_bold_len equ $ - s_call_bold
    s_love  db "    mov rsi, love_msg", 10 
            db "    mov rdx, love_msg_len", 10 
            db "    call rt_print", 10 
    s_love_len equ $ - s_love 
    s_what  db "    mov rsi, what_msg", 10 
            db "    mov rdx, what_msg_len", 10
            db "    call rt_print", 10
    s_what_len equ $ - s_what 
    s_dbg   db "    dbg_"
    s_dbg_len equ $ - s_dbg 
    s_dbg_open  db ` db "[debug] line ` 
    s_dbg_open_len equ $ - s_dbg_open
    s_dbg_colon db `: "`
    s_dbg_colon_len equ $ - s_dbg_colon
    s_dbg_equ db "_len equ $ - dbg_"
    s_dbg_equ_len equ $ - s_dbg_equ
    s_dbg_rsi db "    mov rsi, dbg_"
    s_dbg_rsi_len equ $ - s_dbg_rsi
    s_dbg_rdx db "    mov rdx, dbg_"
    s_dbg_rdx_len equ $ - s_dbg_rdx
section .bss 
    out_fd resq 1 
    num_buf resb 20

section .text 

; create/truncate out_path, saves fd 
emit_open:
    mov rax, 2
    mov rdi, out_path 
    mov rsi, 0x241
    mov rdx, 0o644
    syscall 
    mov [out_fd], rax 
    ret 

; rdx bytes from rsi to output 
; in: rsi = pointer, rdx = length 
emit_str: 
    mov rax, 1
    mov rdi, [out_fd]
    syscall
    ret 

; close output file
emit_close: 
    mov rax, 3
    mov rdi, [out_fd]
    syscall 
    ret 

; input: rax = number 
emit_num:
    lea rcx, [num_buf + 20]
    mov r8, 10
.digit:
    xor rdx, rdx 
    div r8 
    add dl, '0'
    dec rcx 
    mov [rcx], dl 
    test rax, rax 
    jnz .digit 

    ;writing 
    mov rsi, rcx 
    lea rdx, [num_buf + 20]
    sub rdx, rcx 
    call emit_str 
    ret  
