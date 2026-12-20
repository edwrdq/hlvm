default rel 
%include "tokens.inc"
%include "lib.asm"
%include "emit.asm"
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
    call emit_open
    mov rsi, chunk_a 
    mov rdx, chunk_a_len 
    call emit_str
    mov rsi, chunk_b
    mov rdx, chunk_b_len 
    call emit_str
    mov rsi, chunk_c 
    mov rdx, chunk_c_len 
    call emit_str
    call emit_close
    call exit_ok
.and:
    call next_token
    jmp .loop