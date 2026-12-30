# LexerLex

Analisador léxico em C gerado com Flex. Lê um arquivo ou `stdin` e imprime os
tokens da linguagem didática usada na prática: tipos, palavras-chave,
chamadas de sistema, identificadores, números, texto, atribuição, operadores e
separadores.

## Requisitos

- Flex 2.6 ou mais recente;
- GCC ou Clang compatível com C;
- no Windows, MSYS2 UCRT64 com os pacotes Flex e GCC.

## Compilar e executar

Na raiz do projeto:

```sh
mkdir -p build
flex -o build/lexer.c cc.02.pratica.lex.l
gcc -Wall -Wextra -o build/lexer build/lexer.c
printf 'inteiro x <- 10\n' | ./build/lexer
```

A saída esperada contém `TYPE/INT`, `ID/x`, `ASSIGN/ATR` e `NUM/10`.

No MSYS2, use o terminal **MSYS2 UCRT64**. A pasta `build/` guarda arquivos
gerados e executáveis, não é necessário versioná-los.

## Notas da linguagem

Identificadores começam com letra e podem continuar com letras, números ou `_`.
Números podem ter parte decimal. O scanner ignora espaços e tabulações,
contabiliza linhas, reconhece textos entre aspas e informa caracteres sem
regra. `SYM` cobre `(`, `)` e `,`, que aparecem no exemplo de entrada apesar de
não fazerem parte da tabela base de tokens.

O projeto traduz padrões em tokens; ele não valida sintaxe nem executa o
programa analisado. Consulte `docs/uml` para os diagramas.
