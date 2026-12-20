default rel 
%include "tokens.inc"
%include "lib.asm"
%include "lexer.asm"
%include "ir.inc"
%include "parser.asm"

section .text
    global _start 

_start: 
    mov rdi, [rsp + 16] ;argv[1]
    call lexer_init
    call next_token 

    cmp qword [ cur_tok + TOKEN_TYPE ], TOK_EOF
    je .dump_start 
.loop: 
    call parse_statement    ;returns w cur_tok = token after '!'
    cmp qword [ cur_tok + TOKEN_TYPE ], TOK_AND
    je .and
    cmp qword [ cur_tok + TOKEN_TYPE ], TOK_EOF
    jne .loop
.dump_start:
    lea rbx, [ir_buf]
    mov rbp, [ir_count]
.dump:
    test rbp, rbp 
    jz .done 
    mov rsi, [rbx + IR_PTR]
    mov rdx, [rbx + IR_LEN]
    call print_str 
    call print_newline
    add rbx, IR_SIZE
    dec rbp 
    jmp .dump 
.done:
    call exit_ok
.and:
    call next_token
    jmp .loop