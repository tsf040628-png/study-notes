#ifndef _LINK_STACK_H_
#define _LINK_STACK_H_
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef void Stack;
typedef struct _tag_LinkStackNode{
    LinkListConnectedNode node;  //关系节点
    void* item;         //存业务数据
}LinkStackNode; 

#ifndef bool
#define bool int
#define true 1
#define false 0
#endif

Stack* LinkStack_Create();
bool LinkStack_Destory(Stack* stack);
bool LinkStack_Clear(Stack* stack);
bool LinkStack_Push(Stack* stack, void* item);
void* LinkStack_Pop(Stack* stack);
void* LinkStack_Top(Stack* stack);
int LinkStack_GetSize(Stack* stack);
#endif