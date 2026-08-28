#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "linklist.h"
#include "linkstack.h"
//注意栈的业务节点嵌套在链表一格的节点中的
//通过底层函数把用户的业务数据通过指针整合到栈的业务节点中
//实际栈只是链表一格业务节点的一个域而已


//创建一个栈的链式存储相当于创建一个线性表的链式存储
Stack* LinkStack_Create()
{
    return LinkList_Create();
}

//销毁栈相当于销毁链表
bool LinkStack_Destory(Stack* stack)
{
    bool ret;
    //先清空栈
    ret = LinkStack_Clear(stack);
    if (ret == false)
    {
        return false;
    }
    //销毁链表
    ret = LinkList_Destory(stack);
    if (ret == false)
    {
        return false;
    }
    return true;
}

//清空栈的时候涉及到栈元素生命周期的管理
//注意所有栈的元素都是malloc出来的
//要把所有元素弹出，并且释放内存
bool LinkStack_Clear(Stack* stack)
{
    if (stack == NULL)
    {
        return false;
    }
    while(LinkStack_GetSize(stack) > 0)
    {
        LinkStack_Pop(stack);   //在这个函数中释放内存了
    }
    return true;
}

//向栈添加元素相当于向链表头部插入元素
//栈的业务节点void* item转化为链表的业务节点ListNode* listnode
bool LinkStack_Push(Stack* stack, void* item)
{
    LinkStackNode* linkstackdata = NULL;
    bool ret;
    linkstackdata = (LinkStackNode*)malloc(sizeof(LinkStackNode));
    if (linkstackdata == NULL)
    {
        return false;
    }
    memset(linkstackdata,0,sizeof(LinkStackNode));
    //先创建出链表一格，链表一格里添加栈的业务节点
    //栈的业务节点赋值
    linkstackdata->item = item;
    //stackdata 的首地址等于 stackdata->node 的地址  连接链表关系的节点
    //链表头部插入链表格，0号位置
    ret =  LinkList_InsertOneNode(stack ,linkstackdata, 0);
    //插入失败，释放内存
    if (ret == false)
    {
        if (linkstackdata != NULL)
        {
            free(linkstackdata);
            linkstackdata = NULL;
            return false;
        }
    }
    return true;
}
//从栈顶弹出元素相当于从链表头部删除元素
void* LinkStack_Pop(Stack* stack)
{
    void* ret = NULL;   //栈的业务节点
    LinkStackNode* linkstackdata = NULL; //链表的业务节点包含了栈的业务节点
    if (LinkStack_GetSize(stack) <= 0)
    {
        return NULL;
    }
    linkstackdata = (LinkStackNode* )LinkList_DeleteOneNode(stack,0);
    if (linkstackdata == NULL)
    {
        return NULL;
    }
    ret = (void*)linkstackdata->item;
    //因为push中 LinkList_InsertOneNode之前分配了内存
    //所以在Pop中 LinkList_DeleteOneNode之后释放内存
    free(linkstackdata);
    linkstackdata = NULL;
    return ret;
}

//获取栈顶元素相当于获得链表0号位置元素中的iten域的数据
void* LinkStack_Top(Stack* stack)
{
    void* ret = NULL;
    LinkStackNode* linkstackdata = NULL; 
    if (LinkStack_GetSize(stack) <= 0)
    {
        return NULL;
    }
    linkstackdata = (LinkStackNode* )LinkList_GetOneNode(stack,0);
    if (linkstackdata == NULL)
    {
        return NULL;
    }
    ret = (void*)linkstackdata->item;
    return ret;
}
//求栈的大小相当于求线性表的length
int LinkStack_GetSize(Stack* stack)
{
    int ret = 0;
    ret = LinkList_GetLength(stack);
    return ret;
}

