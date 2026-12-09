default rel 
%include "tokens.inc"
%include "lib.asm"
%include "lexer.asm"
%include "parser.asm"
%include "ir.inc"

section .text
    global _start 

_start: 
    mov rdi, [rsp + 16] ;argv[1]
    call lexer_init
    call next_token 
.loop: 
    call parse_statement    ;returns w cur_tok = token after '!'
    cmp qword [ cur_tok + TOKEN_TYPE ], TOK_AND
    je .and
    cmp qword [ cur_tok + TOKEN_TYPE ], TOK_EOF
    jne .loop
    call exit_ok
.and:
    call next_token
    jmp .loop