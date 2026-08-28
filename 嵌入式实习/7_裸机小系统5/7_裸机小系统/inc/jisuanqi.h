#ifndef _LINKSTACK_H

#define _LINKSTACK_H

#include <stdlib.h>
#include <string.h>
#include "def.h"
#include "option.h"
#include "2440addr.h"
#include "2440lib.h"
#include "2440slib.h"
#include "mmu.h"
#include "profile.h"
#include "memtest.h"

#define SUCCESS 10000

#define FAILURE 10001

#define TRUE_my 10002

#define FALSE_my 10003

typedef int Elemtype;

typedef struct node

{

Elemtype data;

struct node *next;

}Node;

typedef struct stack

{

struct node *top;

int count;

}Stack;

int StackInit(Stack **stack);

int StackEmpty(Stack *stack);

int Push(Stack **stack, Elemtype e);

int GetTop(Stack *stack);

int Pop(Stack **stack);

int StackClear(Stack **stack);

int StackDestory(Stack **stack);

#endif


#include "LinkStack.h"

int StackInit(Stack **stack)

{

if(NULL == stack)

{

return FAILURE;

}

*stack = (Stack *)malloc(sizeof(Stack)*1);

if(NULL == *stack)

{

return FAILURE;

}

(*stack)->top = NULL;

(*stack)->count = 0;

return SUCCESS;

}

int StackEmpty(Stack *stack)

{

if(NULL == stack)

{

return FAILURE;

}

return (stack->top == NULL) ? TRUE_my : FALSE_my;

}

int Push(Stack **stack, Elemtype e)

{

if(NULL == stack || NULL == *stack)

{

return FAILURE;

}

Node *p;

p = (Node *)malloc(sizeof(Node));

if(NULL == p)

{

return FAILURE;

}

p->data = e;

p->next = (*stack)->top;

(*stack)->top = p;

(*stack)->count++;

return SUCCESS;

}

int GetTop(Stack *stack)

{

if(NULL == stack)

{

return FAILURE;

}

return stack->top->data;

}

int Pop(Stack **stack)

{

if(NULL == stack || NULL == *stack)

{

return FAILURE;

}

Node *p = (*stack)->top;

Elemtype e = (*stack)->top->data;

(*stack)->top = (*stack)->top->next;

(*stack)->count--;

free(p);

p = NULL;

return e;

}

int StackClear(Stack **stack)

{

if(NULL == stack || NULL == *stack)

{

return FAILURE;

}

Node *p;

while((*stack)->top != NULL)

{

p = (*stack)->top;

(*stack)->top = (*stack)->top->next;

(*stack)->count--;

free(p);

}

return SUCCESS;

}

int StackDestory(Stack **stack)

{

if(NULL == stack || NULL == *stack)

{

return FAILURE;

}

Node *p;

while((*stack)->top != NULL)

{

p = (*stack)->top;

(*stack)->top = (*stack)->top->next;

(*stack)->count--;

free(p);

}

free(*stack);

*stack = NULL;

return SUCCESS;

}