# Assignment 1 — Numeric Data Inspector

## A. Project overview

I wrote a small assembly program to see where numbers go when I copy them or use them in a calculation. I started with one byte, `0x2A`. I loaded it into RAX and checked that the copy in memory was still 42. Then I used the same idea to check the results of calculations with 125 and 8.

## B. Environment and program structure

| My setup | What I used |
|---|---|
| Operating system | Ubuntu |
| Editor and debugger | SASM with GDB |
| Assembler | NASM, Intel syntax |
| Mode | x64 |

The first test is in [setup.asm](src/setup.asm). The full program is in [numeric_inspector.asm](src/numeric_inspector.asm). Open each file separately in SASM. Both have their own main function.

![The first program builds and runs in SASM](docs/screenshots/first-run.png)

In `.data` I put the numbers that already have a value. In `.bss` I reserved space for the copies and results. For example, `sum_result resq 1` gives the sum eight bytes of space. The instructions go in `.text`. The label `main:` marks the start of my function, and `global main` lets the linker find it. At the end, `xor eax, eax` sets the return value to zero and `ret` returns to the caller.

## C. Data representation

| Name | Declaration | Size |
|---|---|---|
| byte_value | `db 0x2A` | 1 byte |
| word_value | `dw 0x1234` | 2 bytes |
| dword_value | `dd 0x12345678` | 4 bytes |
| qword_value | `dq 0x1122334455667788` | 8 bytes |
| first_number | `dq 125` | 8 bytes |
| second_number | `dq 8` | 8 bytes |
| signed_number | `dq -37` | 8 bytes |

Each variable in the table has an address in memory. I also declared `MULTIPLIER equ 3`. This gives the assembler a name for the number 3 without reserving any bytes.

### Answers to the 10 questions

1. **Number systems.** Binary uses base 2, decimal uses base 10 and hexadecimal uses base 16. In hex, the letters A to F stand for 10 to 15.
2. **Converting 42.** 42 is 32 + 8 + 2. That gives `0010 1010` in binary. The first four bits give 2 and the last four give A, so the hex value is `0x2A`.
3. **Sizes.** A byte has 8 bits, a word has 16, a doubleword has 32 and a quadword has 64.
4. **Signed and unsigned.** Unsigned values start at zero. Signed values can also be negative. For example, the byte `11111111` means 255 if I read it as unsigned, or −1 if I read it as signed.
5. **Two’s complement.** To get −29 in eight bits, I start with 29 (`00011101`), flip the bits (`11100010`) and add 1 (`11100011`). My program stores the result in eight *bytes*, so its full hex value is `0xFFFFFFFFFFFFFFE3`.
6. **Little-endian order.** x86-64 keeps the byte order used by earlier x86 processors. The low byte goes at the lowest address. I wrote `0x1122334455667788` in my code, and GDB showed `88 77 66 55 44 33 22 11` when I read it one byte at a time.
7. **Registers and memory.** RAX is a register inside the CPU. A name like `byte_copy` labels a place in memory. The brackets in `mov [byte_copy], rax` tell the CPU where to write the value from RAX.
8. **MOVZX.** It loads a smaller value and fills the extra bits with zeros. My word `0x1234` became `0x0000000000001234` in RCX.
9. **MOV and MOVZX.** I used `mov` to copy values of the same width and `movzx` to load a byte or word into a wider register. For the doubleword I used `mov edx, [dword_value]`. Writing to EDX automatically clears the upper half of RDX.
10. **Instruction pointer and general-purpose registers.** RIP keeps track of the next instruction. The other registers can hold numbers or addresses while the program runs. I kept 125 in R9 and 8 in R10 so I could use them again for each calculation.

## D. Implementation and results

### Copying the inputs

I checked the registers first, then used `x/6gx &byte_copy` to read the six copies together.

| Input | Register | Copy in memory | Value I saw (hex) |
|---|---|---|---|
| byte_value | RAX | byte_copy | 2A |
| word_value | RCX | word_copy | 1234 |
| dword_value | EDX → RDX | dword_copy | 12345678 |
| qword_value | R8 | qword_copy | 1122334455667788 |
| first_number | R9 | first_copy | 7D |
| second_number | R10 | second_copy | 08 |

![Six values copied into memory](docs/screenshots/memory-copies.png)

*The last two copies are 7D and 08 in hex, which match my inputs 125 and 8.*

![Values in RDX, R8, R9 and R10](docs/screenshots/registers.png)

*R9 and R10 still hold both inputs before the first calculation.*

![RAX, RCX and the individual bytes of qword_value](docs/screenshots/little-endian.png)

*The first byte at address 0x404057 is 88. The last byte is 11.*

### Checking the calculations

For each of the first three calculations I copied 125 from R9 into RAX again. Otherwise the next calculation would start with the previous result. For `div r10` I also cleared RDX because the CPU uses RDX and RAX together as the dividend. After division I saved RAX as the quotient and RDX as the remainder. For the last addition I loaded −37 into RAX and added the 8 in R10.

| Calculation | Instruction | Expected | GDB |
|---|---|---:|---:|
| 125 + 8 | ADD | 133 | 133 |
| 125 − 8 | SUB | 117 | 117 |
| 125 × 8 | IMUL | 1000 | 1000 |
| 125 ÷ 8, quotient | DIV | 15 | 15 |
| 125 ÷ 8, remainder | DIV | 5 | 5 |
| −37 + 8 | ADD | −29 | −29 |

![All six results at the final breakpoint](docs/screenshots/arithmetic-results.png)

*I stopped at the final `xor eax, eax`, just after saving the signed sum. The last number in the GDB output is −29.*

## E. How to run it

1. Open `src/numeric_inspector.asm` in SASM. In the build settings choose **NASM** and **x64**, then click **Build and Run**. The output panel stays empty because the program stores its results in memory.
2. To see the results, click the line number next to the last `xor eax, eax` to set a breakpoint. Start debugging. If SASM stops at the start of `main`, type `continue` in the GDB command field and click **Execute**.
3. At the final breakpoint, run `x/6gd &sum_result` with the **Print** box unchecked. This shows all six results as decimal numbers. To see the bits of −29 in hex, use `x/1gx &signed_sum_result`.

## F. Reflection

The part that took me the longest was choosing where to stop in the debugger. At first I stopped on `mov [byte_copy], rax`. RAX already held 42, but the yellow line was the instruction SASM was about to run. After one more step, I could see 42 in memory too. That helped me check the rest of the program: I put the final breakpoint just after the last store.

In C++ I would write `125 / 8` and `125 % 8` to get the two answers. Here one `div` gave me both. Seeing 15 and 5 next to each other in memory made the division easier to follow because I could check it by hand: 15 × 8 + 5 = 125.
