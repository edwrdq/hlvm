section .data
    err_syntax db "say that again", 10
    err_syntax_len equ $ - err_syntax
    kw_print db "print"
    err_too_many db "overeating", 10
    err_too_many_len equ $ - err_too_many
    kw_love db "<3"

section .bss    
    str_start resq 1
    str_len resq 1
    ir_count resq 1
    ir_buf resb IR_SIZE * IR_MAX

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
    cmp qword [cur_tok + TOKEN_TYPE], TOK_QUESTION 
    jne .no_question 
    call next_token 
    mov rdi, TOK_BANG 
    call expect 
    call next_token
    ret
.no_question:
    mov rdi, TOK_BANG 
    call expect 
    ;overflow checker timeeeeeeeeeeeeeeeeeeeeeeee
    cmp qword [ir_count], IR_MAX 
    jae .too_many 

    ;free slot 
    mov rax, [ir_count]
    shl rax, 5
    lea rcx, [ir_buf]
    add rcx, rax 

    ;fill 
    mov qword [rcx + IR_OP], IR_PRINT
    mov rax, [str_start]
    mov [rcx + IR_PTR], rax 
    mov rax, [str_len]
    mov [rcx + IR_LEN], rax
    mov qword [rcx + IR_FLAGS], 0

    ;bold check
    cmp qword [cur_tok + TOKEN_LEN], 2
    jb .not_bold
    or qword [rcx + IR_FLAGS], FLAG_BOLD
.not_bold: 
    inc qword [ir_count]
    call next_token
    cmp qword [cur_tok + TOKEN_TYPE], TOK_QUESTION 
    jne .no_what
    mov rax, [ir_count]
    sub rax, 1
    shl rax, 5
    lea rcx, [ir_buf]
    add rcx, rax 
    or qword [rcx + IR_FLAGS], FLAG_WHAT
    call next_token
.no_what:
    cmp qword [cur_tok + TOKEN_TYPE], TOK_IDENT 
    jne .done 
    cmp qword [cur_tok + TOKEN_LEN], 2
    jne .done 
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_love 
    mov rdx, 2
    call mem_eq 
    test rax, rax 
    jz .done 
    mov rax, [ir_count]
    sub rax, 1
    shl rax, 5
    lea rcx, [ir_buf]
    add rcx, rax 
    or qword [rcx + IR_FLAGS], FLAG_LOVE
    call next_token 
.done:
    ret 
.too_many: 
    mov rsi, err_too_many
    mov rdx, err_too_many_len
    call die 