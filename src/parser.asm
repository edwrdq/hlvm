section .data
    err_syntax db "say that again", 10
    err_syntax_len equ $ - err_syntax
    kw_print db "print"

section .bss    
    str_start resq 1
    str_len resq 1
    ir_count resq 1
    ir_buf resb IR_SIZE * 1024
    bold resq 1

section .text
    ;expect: rdi = expected type, on success cur_tok remains holding the token 
    expect:
        cmp qword [cur_tok + TOKEN_TYPE], rdi
        jne syntax_error
        ret

syntax_error:
    mov rsi, err_syntax
    mov rdx, err_syntax_len
    call die 

parse_statement: 
    mov rdi, TOK_IDENT
    call expect 
    cmp qword [cur_tok + TOKEN_LEN], 5
    jne syntax_error
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_print  
    mov rdx, 5
    call mem_eq 
    test rax, rax
    jz syntax_error
    call next_token
    mov rdi, TOK_LPAREN
    call expect
    call next_token 
    mov rdi, TOK_STRING
    call expect
    mov rax, [cur_tok + TOKEN_START]
    mov [str_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [str_len], rax 
    call next_token 
    mov rdi, TOK_RPAREN
    call expect
    call next_token
    mov rdi, TOK_BANG
    call expect 
    ;overflow checker timeeeeeeeeeeeeeeeeeeeeeeee


.not_bold: 
    call next_token
    ret