VAR_SIZE equ 64
VAR_NAME equ 0 
VAR_NAMELEN equ 8 
VAR_VAL equ 16 
VAR_VALLEN equ 24
VAR_FLAGS equ 32
VAR_TYPE equ 40 
VAR_MAX equ 1024
NODE_SIZE equ 24
NODE_STR equ 0 
NODE_LEN equ 8 
NODE_NEXT equ 16 
NODE_MAX equ 1024
section .data
    err_syntax db "say that again", 10
    err_syntax_len equ $ - err_syntax
    kw_print db "print"
    err_too_many db "overeating", 10
    err_too_many_len equ $ - err_too_many
    kw_love db "<3"
    kw_var db "var" 
    err_undef db "what???", 10 
    err_undef_len equ $ - err_undef 
    kw_const db "const"
    err_talking db "stop talking over me", 10
    err_talking_len equ $ - err_talking
    err_pepper db "get away from me ew", 10, "*pepper spray*", 10 
    err_pepper_len equ $ - err_pepper
    kw_stack db "stack"
    kw_push db "push"
    kw_peek db "peek"
    err_empty db "nothing here. just like my fridge. pls add food grant hack club", 10
    err_empty_len equ $ - err_empty
section .bss    
    str_start resq 1
    str_len resq 1
    ir_count resq 1
    ir_buf resb IR_SIZE * IR_MAX
    stmt_line resq 1 
    stmt_start resq 1 
    stmt_srclen resq 1
    stmt_flags resq 1 
    var_count resq 1 
    var_buf resb VAR_SIZE * VAR_MAX 
    name_start resq 1 
    name_len resq 1
    var_const resq 1 
    node_count resq 1 
    node_buf resb NODE_SIZE * NODE_MAX
    push_target resq 1 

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
find_var:
    xor rbx, rbx 
.loop:
    cmp rbx, [var_count]
    jae .undefined 
    mov rcx, rbx 
    shl rcx, 6 
    lea rax, [var_buf]
    add rcx, rax 

    mov rdx, [rcx + VAR_NAMELEN]
    cmp rdx, [name_len] 
    jne .next 
    push rcx
    mov rsi, [rcx + VAR_NAME]
    mov rdi, [name_start]
    call mem_eq
    pop rcx 
    test rax, rax 
    jnz .found 
.next:
    inc rbx 
    jmp .loop 
.found:
    ret 
.undefined: 
    xor rax, rax 
    ret 

parse_statement: 
    mov rdi, TOK_IDENT
    call expect 
    mov rax, [cur_tok + TOKEN_LINE]
    mov [stmt_line], rax 
    mov rax, [cur_tok + TOKEN_START]
    mov [stmt_start], rax 
    cmp qword [cur_tok + TOKEN_LEN], 3 
    je .maybe_var 
    cmp qword [cur_tok + TOKEN_LEN], 4 
    je .maybe_push 
    cmp qword [cur_tok + TOKEN_LEN], 5
    jne .assign
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_print  
    mov rdx, 5
    call mem_eq 
    test rax, rax
    jz .maybe_const 
    call next_token
    mov rdi, TOK_LPAREN
    call expect
    call next_token 
    cmp qword [cur_tok + TOKEN_TYPE], TOK_IDENT
    jne .literal 
    cmp qword [cur_tok + TOKEN_LEN], 4
    jne .print_var 
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_peek
    mov rdx, 4 
    call mem_eq
    test rax, rax 
    jz .print_var
    call next_token
    mov rdi, TOK_LPAREN
    call expect 
    call next_token
    mov rdi, TOK_IDENT
    call expect 
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax
    call find_var 
    test rax, rax 
    jz .no_var 
    cmp qword [rcx + VAR_TYPE], 1 
    jne .no_var 
    mov rdx, [rcx + VAR_VAL]
    test rdx, rdx 
    jz .empty_stack 
    mov rax, [rdx + NODE_STR]
    mov [str_start], rax
    mov rax, [rdx + NODE_LEN]
    mov [str_len], rax
    call next_token
    mov rdi, TOK_RPAREN
    call expect 
    jmp .got_value 
.print_var: 
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax
    call find_var 
    test rax, rax 
    jz .no_var
    cmp qword [rcx + VAR_TYPE], 0 
    jne .no_var 
    mov rax, [rcx + VAR_VAL]
    mov [str_start], rax 
    mov rax, [rcx + VAR_VALLEN]
    mov [str_len], rax 
    jmp .got_value
.literal:
    mov rdi, TOK_STRING
    call expect
    mov rax, [cur_tok + TOKEN_START]
    mov [str_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [str_len], rax
.got_value: 
    call next_token 
    mov rdi, TOK_RPAREN
    call expect
    call next_token 
    cmp qword [cur_tok + TOKEN_TYPE], TOK_QUESTION 
    jne .no_question 
    mov rax, [cur_tok + TOKEN_START]
    sub rax, [stmt_start]
    inc rax 
    mov [stmt_srclen], rax 
    call next_token 
    cmp qword [cur_tok + TOKEN_TYPE], TOK_BANG
    jne .debug 
    call next_token
    ret 
.debug: 
    mov qword [stmt_flags], FLAG_DEBUG
    jmp .store 
.no_question:
    mov qword [stmt_flags], 0
    mov rdi, TOK_BANG
    call expect 
.store:
    ;overflow checker timeeeeeeeeeeeeeeeeeeeeeeee
    cmp qword [ir_count], IR_MAX 
    jae .too_many 

    ;free slot 
    mov rax, [ir_count]
    shl rax, 6
    lea rcx, [ir_buf]
    add rcx, rax 

    ;fill 
    mov qword [rcx + IR_OP], IR_PRINT
    mov rax, [str_start]
    mov [rcx + IR_PTR], rax 
    mov rax, [str_len]
    mov [rcx + IR_LEN], rax
    mov rax, [stmt_flags]
    mov [rcx + IR_FLAGS], rax 
    mov rax, [stmt_line]
    mov [rcx + IR_LINE], rax 
    mov rax, [stmt_start]
    mov [rcx + IR_SRC], rax 
    mov rax, [stmt_srclen]
    mov [rcx + IR_SRCLEN], rax 

    cmp qword [stmt_flags], FLAG_DEBUG
    jne .bold_check 
    inc qword [ir_count]
    jmp .no_what

.bold_check:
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
    shl rax, 6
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
    shl rax, 6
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
.maybe_var: 
    mov rsi, [cur_tok + TOKEN_START] 
    mov rdi, kw_var 
    mov rdx, 3
    call mem_eq 
    test rax, rax 
    jz .assign 
    mov qword [var_const], 0
.decl:
    call next_token
    mov rdi, TOK_IDENT
    call expect
    cmp qword [cur_tok + TOKEN_LEN], 3 
    jne .check_const 
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_var
    mov rdx, 3 
    call mem_eq
    test rax, rax 
    jz syntax_error
    jmp .second_ok
.check_const: 
    cmp qword [cur_tok + TOKEN_LEN], 5 
    jne syntax_error
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_const 
    mov rdx, 5 
    call mem_eq
    test rax, rax 
    jz syntax_error
.second_ok: 
    call next_token 
    mov rdi, TOK_IDENT 
    call expect 
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax  
    call next_token
    mov rax, [name_start]
    add rax, [name_len]
    cmp byte [rax - 1], '=' 
    je .spray 
    mov rdi, TOK_EQUALS
    call expect
    mov rax, [cur_tok + TOKEN_START]
    cmp byte [rax + 1], '"'
    je .spray 
    call next_token
    mov rdi, TOK_STRING
    call expect 
    mov rax, [cur_tok + TOKEN_START]
    mov [str_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [str_len], rax 
    call next_token
    mov rdi, TOK_BANG
    call expect
    call find_var 
    test rax, rax 
    jnz .locked 
    cmp qword [var_count], VAR_MAX 
    jae .too_many
    mov rax, [var_count]
    shl rax, 6
    lea rcx, [var_buf]
    add rcx, rax 

    mov rax, [name_start]
    mov [rcx + VAR_NAME], rax 
    mov rax, [name_len]
    mov [rcx + VAR_NAMELEN], rax 
    mov rax, [str_start]
    mov [rcx + VAR_VAL], rax 
    mov rax, [str_len]
    mov [rcx + VAR_VALLEN], rax 

    mov rax, [var_const]
    mov [rcx + VAR_FLAGS], rax 

    inc qword [var_count]
    call next_token
    ret 
.maybe_const: 
    mov rsi, [cur_tok + TOKEN_START] 
    mov rdi, kw_const
    mov rdx, 5 
    call mem_eq
    test rax, rax 
    jz .maybe_stack 
    mov qword [var_const], 1
    jmp .decl 
.maybe_stack:
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_stack 
    mov rdx, 5 
    call mem_eq
    test rax, rax 
    jz .assign 
    call next_token
    mov rdi, TOK_IDENT 
    call expect 
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax 
    call next_token
    mov rdi, TOK_BANG 
    call expect
    call find_var 
    test rax, rax 
    jnz .locked 
    cmp qword [var_count], VAR_MAX
    jae .too_many

    mov rax, [var_count]
    shl rax, 6
    lea rcx, [var_buf]
    add rcx, rax

    mov rax, [name_start]
    mov [rcx + VAR_NAME], rax
    mov rax, [name_len]
    mov [rcx + VAR_NAMELEN], rax

    mov qword [rcx + VAR_VAL], 0
    mov qword [rcx + VAR_TYPE], 1

    inc qword [var_count]
    call next_token 
    ret 
.maybe_push: 
    mov rsi, [cur_tok + TOKEN_START]
    mov rdi, kw_push
    mov rdx, 4 
    call mem_eq
    test rax, rax 
    jz .assign 
    call next_token 
    mov rdi, TOK_LPAREN 
    call expect 
    call next_token
    mov rdi, TOK_IDENT
    call expect
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax
    call find_var 
    test rax, rax 
    jz .no_var 
    cmp qword [rcx + VAR_TYPE], 1
    jne .no_var 
    mov [push_target], rcx 
    call next_token 
    cmp qword [cur_tok + TOKEN_TYPE], TOK_IDENT
    jne .push_literal 
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax
    call find_var 
    test rax, rax 
    jz .no_var 
    cmp qword [rcx + VAR_TYPE], 0 
    jne .no_var 
    mov rax, [rcx + VAR_VAL]
    mov [str_start], rax
    mov rax, [rcx + VAR_VALLEN]
    mov [str_len], rax
    jmp .push_value
.push_literal: 
    mov rdi, TOK_STRING
    call expect     
    mov rax, [cur_tok + TOKEN_START]
    mov [str_start], rax
    mov rax, [cur_tok + TOKEN_LEN]
    mov [str_len], rax
.push_value: 
    call next_token
    mov rdi, TOK_RPAREN 
    call expect 
    call next_token
    mov rdi, TOK_BANG
    call expect 
    cmp qword [node_count], NODE_MAX
    jae .too_many 
    mov rax, [node_count]
    imul rax, NODE_SIZE
    lea rcx, [node_buf]
    add rcx, rax 
    mov rax, [str_start]
    mov [rcx + NODE_STR], rax
    mov rax, [str_len]
    mov [rcx + NODE_LEN], rax
    mov rdx, [push_target]
    mov rax, [rdx + VAR_VAL]
    mov [rcx + NODE_NEXT], rax 
    mov [rdx + VAR_VAL], rcx 
    inc qword[node_count]
    call next_token
    ret 

.assign: 
    mov rax, [cur_tok + TOKEN_START]
    mov [name_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [name_len], rax 

    call next_token 
    mov rax, [name_start]
    add rax, [name_len]
    cmp byte [rax - 1], '=' 
    je .spray
    mov rdi, TOK_EQUALS
    call expect
    mov rax, [cur_tok + TOKEN_START]
    cmp byte [rax + 1], '"'
    je .spray 
    call next_token
    mov rdi, TOK_STRING
    call expect
    mov rax, [cur_tok + TOKEN_START]
    mov [str_start], rax 
    mov rax, [cur_tok + TOKEN_LEN]
    mov [str_len], rax 
    call next_token
    mov rdi, TOK_BANG 
    call expect 

    call find_var 
    test rax, rax 
    jz .no_var
    cmp qword [rcx + VAR_TYPE], 0 
    jne .no_var 
    cmp qword [rcx + VAR_FLAGS], 0 
    jne .locked
    mov rax, [str_start]
    mov [rcx + VAR_VAL], rax 
    mov rax, [str_len]
    mov [rcx + VAR_VALLEN], rax 

    call next_token 
    ret 
.locked: 
    mov rsi, err_talking
    mov rdx, err_talking_len
    call die
.spray:
    mov rsi, err_pepper
    mov rdx, err_pepper_len
    call die 
.no_var: 
    mov rsi, err_undef 
    mov rdx, err_undef_len
    call die 
.empty_stack: 
    mov rsi, err_empty
    mov rdx, err_empty_len
    call die 