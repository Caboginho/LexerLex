%option noyywrap
%option nounput
%option noinput

%{
#include <stdio.h>
#include <stdlib.h>

/*
 * Componentes da equipe:
 * - George Silva Alves, 201620032
 *
 * Solucao da pratica cc.02.pratica.lex.pdf baseada na estrutura mostrada
 * em cc.03.lexica.pdf:
 * 1. Secao de definicoes
 * 2. Regras de traducao entre %% e %%
 * 3. Funcoes auxiliares e main para imprimir os tokens
 *
 * Definicoes regulares da pratica:
 * letra   -> [A-Za-z]
 * digito  -> [0-9]
 * id      -> letra(letra|digito|_)*
 * num     -> digito+(\.digito+)?
 * texto   -> \"([^\"\n]|\\\")*\"
 * ws      -> [ \t\r]+
 *
 * Observacao:
 * O enunciado traz parenteses e virgula no programa exemplo. Como a tabela
 * de tokens da pratica nao lista esses simbolos, foi incluido o token
 * complementar SYM, no mesmo espirito do exemplo dos slides de Lex.
 */

enum Tokens {
    TYPE = 256,
    KEY,
    SYSCALL,
    ID,
    NUM,
    EXPR,
    ASSIGN,
    OP,
    RELOP,
    SYM
};

enum Atributos {
    INT = 1,
    DBL,
    CHR,
    IF,
    THN,
    ELS,
    FI,
    SWT,
    CSE,
    TWS,
    RD,
    WR,
    ATR,
    PLS,
    MNS,
    TMS,
    DVS,
    EQ,
    LT,
    LE,
    GT,
    GE,
    NE
};

int linha = 1;
int atributo = 0;

static const char *nome_token(int token);
static const char *nome_atributo(int token, int attr);
static void imprimir_token(int token);
%}

letra      [A-Za-z]
digito     [0-9]
id         {letra}({letra}|{digito}|_)*
num        {digito}+(\.{digito}+)?
texto      \"([^\"\n]|\\\")*\"
ws         [ \t\r]+
sym        [(),]

%%

{ws}           { /* Ignora espacos e tabulacoes, como indicado nos slides. */ }
"\n"           { linha++; }

"inteiro"      { atributo = INT; return(TYPE); }
"real"         { atributo = DBL; return(TYPE); }
"caracter"     { atributo = CHR; return(TYPE); }

"se"           { atributo = IF; return(KEY); }
"entao"        { atributo = THN; return(KEY); }
"senao"        { atributo = ELS; return(KEY); }
"fimse"        { atributo = FI; return(KEY); }
"escolha"      { atributo = SWT; return(KEY); }
"caso"         { atributo = CSE; return(KEY); }
"fimescolha"   { atributo = TWS; return(KEY); }

"ler"          { atributo = RD; return(SYSCALL); }
"escrever"     { atributo = WR; return(SYSCALL); }

"<-"           { atributo = ATR; return(ASSIGN); }

"<="           { atributo = LE; return(RELOP); }
">="           { atributo = GE; return(RELOP); }
"<>"           { atributo = NE; return(RELOP); }
"="            { atributo = EQ; return(RELOP); }
"<"            { atributo = LT; return(RELOP); }
">"            { atributo = GT; return(RELOP); }

"+"            { atributo = PLS; return(OP); }
"-"            { atributo = MNS; return(OP); }
"*"            { atributo = TMS; return(OP); }
"/"            { atributo = DVS; return(OP); }

{texto}        { atributo = 0; return(EXPR); }
{num}          { atributo = 0; return(NUM); }
{id}           { atributo = 0; return(ID); }
{sym}          { atributo = (int) yytext[0]; return(SYM); }

.              {
                   fprintf(stderr,
                           "Erro lexico na linha %d: lexema invalido \"%s\"\n",
                           linha,
                           yytext);
               }

%%

static const char *nome_token(int token) {
    switch (token) {
        case TYPE: return "TYPE";
        case KEY: return "KEY";
        case SYSCALL: return "SYSCALL";
        case ID: return "ID";
        case NUM: return "NUM";
        case EXPR: return "EXPR";
        case ASSIGN: return "ASSIGN";
        case OP: return "OP";
        case RELOP: return "RELOP";
        case SYM: return "SYM";
        default: return "UNKNOWN";
    }
}

static const char *nome_atributo(int token, int attr) {
    if (token == SYM) {
        switch (attr) {
            case '(': return "(";
            case ')': return ")";
            case ',': return ",";
            default: return "?";
        }
    }

    switch (attr) {
        case INT: return "INT";
        case DBL: return "DBL";
        case CHR: return "CHR";
        case IF: return "IF";
        case THN: return "THN";
        case ELS: return "ELS";
        case FI: return "FI";
        case SWT: return "SWT";
        case CSE: return "CSE";
        case TWS: return "TWS";
        case RD: return "RD";
        case WR: return "WR";
        case ATR: return "ATR";
        case PLS: return "PLS";
        case MNS: return "MNS";
        case TMS: return "TMS";
        case DVS: return "DVS";
        case EQ: return "EQ";
        case LT: return "LT";
        case LE: return "LE";
        case GT: return "GT";
        case GE: return "GE";
        case NE: return "NE";
        default: return "-";
    }
}

static void imprimir_token(int token) {
    if (token == ID || token == NUM || token == EXPR) {
        printf("<%s, %s>\n", nome_token(token), yytext);
    } else {
        printf("<%s, %s>\n", nome_token(token), nome_atributo(token, atributo));
    }
}

int main(int argc, char **argv) {
    FILE *input = stdin;
    int token;

    if (argc > 1) {
        input = fopen(argv[1], "r");
        if (input == NULL) {
            fprintf(stderr, "Nao foi possivel abrir o arquivo %s\n", argv[1]);
            return 1;
        }
        yyin = input;
    }

    printf("Lista de tokens encontrados:\n");

    do {
        token = yylex();
        if (token != 0) {
            imprimir_token(token);
        }
    } while (token != 0);

    if (input != stdin) {
        fclose(input);
    }

    return 0;
}
