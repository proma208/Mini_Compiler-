#include "tac.h"
#include <stdio.h>
#include <stdlib.h>

static FILE* tf = NULL;

void tac_init(const char* filename){
    tf = fopen(filename,"w");
    if(!tf){ perror("fopen"); exit(1); }
}

void tac_emit(const char* op,const char* res,const char* arg1,const char* arg2){
    if(!tf) return;
    static int line_no=1;
    fprintf(tf,"%d: %s",line_no++,op);
    if(res) fprintf(tf," %s",res);
    if(arg1) fprintf(tf," %s",arg1);
    if(arg2) fprintf(tf," %s",arg2);
    fprintf(tf,"\n");
}

void tac_close(void){
    if(tf) fclose(tf);
}
