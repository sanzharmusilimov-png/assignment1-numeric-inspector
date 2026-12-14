default rel

section .data
    byte_value      db 0x2A
    word_value      dw 0x1234
    dword_value     dd 0x12345678
    qword_value     dq 0x1122334455667788
    first_number    dq 125
    second_number   dq 8
    signed_number   dq -37
    MULTIPLIER      equ 3

section .bss
    byte_copy         resq 1
    word_copy         resq 1
    dword_copy        resq 1
    qword_copy        resq 1
    first_copy        resq 1
    second_copy       resq 1

    sum_result        resq 1
    difference_result resq 1
    product_result    resq 1
    quotient_result   resq 1
    remainder_result  resq 1
    signed_sum_result resq 1

section .text
global main
main:
    push rbp
    mov rbp, rsp

    ; Fill the high bits with zeros when loading the byte and word.
    movzx rax, byte [byte_value]
    mov [byte_copy], rax
    movzx rcx, word [word_value]
    mov [word_copy], rcx

    ; A write to EDX also clears the upper 32 bits of RDX.
    mov edx, [dword_value]
    mov [dword_copy], rdx
    mov r8, [qword_value]
    mov [qword_copy], r8

    ; Keep both inputs so each calculation can start with the same numbers.
    mov r9, [first_number]
    mov [first_copy], r9
    mov r10, [second_number]
    mov [second_copy], r10

    mov rax, r9
    add rax, r10
    mov [sum_result], rax

    mov rax, r9
    sub rax, r10
    mov [difference_result], rax

    mov rax, r9
    imul rax, r10
    mov [product_result], rax

    ; DIV reads RDX:RAX and returns the quotient in RAX, remainder in RDX.
    mov rax, r9
    xor edx, edx
    div r10
    mov [quotient_result], rax
    mov [remainder_result], rdx

    ; ADD also works with the two's-complement value stored in signed_number.
    mov rax, [signed_number]
    add rax, r10
    mov [signed_sum_result], rax

    xor eax, eax
    pop rbp
    ret

section .note.GNU-stack noalloc noexec nowrite progbits
