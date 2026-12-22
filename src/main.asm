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
.done:
    call emit_open
    mov rsi, chunk_a
    mov rdx, chunk_a_len
    call emit_str 

    lea rbx, [ir_buf]
    mov rbp, [ir_count]
    xor r12, r12
.data_loop:
    test rbp, rbp 
    jz .data_done 

    mov rsi, s_msg 
    mov rdx, s_msg_len
    call emit_str 
    mov rax, r12 
    call emit_num 
    mov rsi, db_msg 
    mov rdx, db_msg_len
    call emit_str 
    mov r13, [rbx + IR_PTR]
    mov r14, [rbx + IR_LEN]
.byte_loop:
    test r14, r14 
    jz .bytes_done 
    movzx rax, byte [r13]
    cmp al, 92 
    jne .emit_byte
    cmp r14, 2
    jb .emit_byte 
    cmp byte [r13 + 1], 'n'
    je .esc_newline 
    cmp byte [r13 + 1], 't'
    je .esc_tab 
    jmp .emit_byte
.esc_newline:
    mov rax, 10
    jmp .esc_done 
.esc_tab:
    mov rax, 9
.esc_done:
    inc r13 
    dec r14 
.emit_byte: 
    call emit_num 
    inc r13 
    dec r14 
    jz .bytes_done 
    mov rsi, s_comma 
    mov rdx, s_comma_len
    call emit_str
    jmp .byte_loop
.bytes_done:
    mov rsi, s_close 
    mov rdx, s_close_len
    call emit_str
    mov rsi, s_msg
    mov rdx, s_msg_len
    call emit_str
    mov rax, r12 
    call emit_num
    mov rsi, s_len
    mov rdx, s_len_len
    call emit_str 
    mov rax, r12 
    call emit_num 
    mov rsi, s_nl 
    mov rdx, 1 
    call emit_str 

    test qword [rbx + IR_FLAGS], FLAG_DEBUG
    jz .no_dbg_data 
    mov rsi, s_dbg 
    mov rdx, s_dbg_len
    call emit_str
    mov rax, r12 
    call emit_num 
    mov rsi, s_dbg_open 
    mov rdx, s_dbg_open_len
    call emit_str
    mov rax, [rbx + IR_LINE]
    call emit_num
    mov rsi, s_dbg_colon
    mov rdx, s_dbg_colon_len
    call emit_str

    mov r13, [rbx + IR_SRC]
    mov r14, [rbx + IR_SRCLEN]
.dbg_loop:
    test r14, r14 
    jz .dbg_done 
    mov rsi, s_comma 
    mov rdx, s_comma_len
    call emit_str
    movzx rax, byte [r13]
    call emit_num
    inc r13 
    dec r14 
    jmp .dbg_loop 
.dbg_done: 
    mov rsi, s_nl 
    mov rdx, 1 
    call emit_str
    mov rsi, s_dbg 
    mov rdx, s_dbg_len
    call emit_str
    mov rax, r12 
    call emit_num
    mov rsi, s_dbg_equ
    mov rdx, s_dbg_equ_len
    call emit_str
    mov rax, r12 
    call emit_num 
    mov rsi, s_nl 
    mov rdx, 1
    call emit_str
.no_dbg_data:
    add rbx, IR_SIZE
    inc r12 
    dec rbp 
    jmp .data_loop 
.data_done: 
    mov rsi, chunk_b 
    mov rdx, chunk_b_len
    call emit_str

    lea rbx, [ir_buf]
    mov rbp, [ir_count]
    xor r12, r12 
.call_loop: 
    test rbp, rbp 
    jz .call_done 

    mov rsi, s_rsi 
    mov rdx, s_rsi_len
    call emit_str
    mov rax, r12 
    call emit_num
    mov rsi, s_nl
    mov rdx, 1 
    call emit_str

    mov rsi, s_rdx 
    mov rdx, s_rdx_len
    call emit_str
    mov rax, r12 
    call emit_num
    mov rsi, s_len2
    mov rdx, s_len2_len
    call emit_str

    test qword [rbx + IR_FLAGS], FLAG_BOLD
    jz .not_bold
    mov rsi, s_call_bold
    mov rdx, s_call_bold_len
    jmp .write_call 

.not_bold: 
    mov rsi, s_call 
    mov rdx, s_call_len
.write_call: 
    call emit_str
    test qword [rbx + IR_FLAGS], FLAG_DEBUG
    jz .no_dbg_call
    mov rsi, s_dbg_rsi 
    mov rdx, s_dbg_rsi_len 
    call emit_str
    mov rax, r12 
    call emit_num
    mov rsi, s_nl 
    mov rdx, 1 
    call emit_str 
    mov rsi, s_dbg_rdx 
    mov rdx, s_dbg_rdx_len
    call emit_str 
    mov rax, r12 
    call emit_num 
    mov rsi, s_len2 
    mov rdx, s_len2_len
    call emit_str 
    mov rsi, s_call 
    mov rdx, s_call_len 
    call emit_str 
.no_dbg_call:
    test qword [rbx + IR_FLAGS], FLAG_WHAT
    jz .no_what
    mov rsi, s_what
    mov rdx, s_what_len 
    call emit_str
.no_what:
    test qword [rbx + IR_FLAGS], FLAG_LOVE 
    jz .no_love 
    mov rsi, s_love 
    mov rdx, s_love_len
    call emit_str 
.no_love: 
    add rbx, IR_SIZE
    inc r12 
    dec rbp 
    jmp .call_loop 
.call_done:
    mov rsi, chunk_c
    mov rdx, chunk_c_len
    call emit_str
    call emit_close
    call exit_ok
.and:
    call next_token
    jmp .loop