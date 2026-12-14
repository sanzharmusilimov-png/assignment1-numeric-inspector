default rel

section .data
    byte_value db 0x2A

section .bss
    byte_copy resq 1

section .text
global main
main:
    push rbp
    mov rbp, rsp
    movzx rax, byte [byte_value]
    mov [byte_copy], rax
    xor eax, eax
    pop rbp
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
