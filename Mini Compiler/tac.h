#ifndef TAC_H
#define TAC_H

void tac_init(const char* filename);
void tac_emit(const char* op, const char* res, const char* arg1, const char* arg2);
void tac_close(void);

#endif
