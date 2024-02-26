# 跨文件样式复用

### 介绍

本示例主要介绍了跨文件样式复用的场景。 该场景用于解决不同文件中的组件使用相同的样式导致存在大量冗余重复代码的问题。

### 效果图预览

<img src="../../product/entry/src/main/resources/base/media/dynamic_attributes.gif" width="200"> 

**使用说明**：

1. 点击页面一的list列表跳转页面二
2. 页面二复用页面一的样式

## 实现思路
1. 自定义class实现AttributeModifier接口，eport导出。

   ```javascript
   //attributeModifier.ets
   export class MyButtonModifier implements AttributeModifier<ButtonAttribute> {
     applyNormalAttribute(instance: ButtonAttribute): void {
       instance.height(30)
       instance.width(90)
       instance.linearGradient({
         angle: 90,
         colors: [['#EE7600', 0.5], ['#FF4500', 1.0]]
       })
     }
   }
   ```

2. import自定义的AttributeModifier类到ets页面，实例化赋值给我一个变量

   ```javascript
   //ShoppingCart.ets
   import { MyButtonModifier, MyTextModifier } from '../common/attributeModifier';
   
   @Entry
   @Component
     struct PageOne {
     //实例化AttributeModifie类
     @State buttonModifie: MyButtonModifier = new MyButtonModifier();
     ...    
   }
   
   //Details.ets
   @Entry
   @Component
     struct PageOne {
     //实例化AttributeModifie类
     @State buttonModifie: MyButtonModifier = new MyButtonModifier();
     ...    
   }
   ```

3. 组件设置attributeModifier属性，调用AttributeModifier类中定义的样式。

   ```javascript
   Button('结算')
     .attributeModifier(this.buttonModifie) //引用组件样式
   ```



### 高性能知识点

本示例使用了动态属性设置，实现了跨文件样式复用，减少了工程很多冗余重复的代码。

### 工程结构&模块类型

   ```
   |---common
   |   |---attributeModifier.ets                          // 动态数据设置
   |   |---LazyForEach.ets                                // 懒加载
   |---pages
   |   |---PageOne.ets                             // 页面一：购物车
   |   |---PageTwo.ets                // 页面二：详情页
   ```

### 模块依赖
**不涉及**

### 参考资料

[动态属性设置]([动态属性设置-通用属性-组件通用信息-基于ArkTS的声明式开发范式-ArkTS组件-ArkUI API参考-开发 | 华为开发者联盟 (huawei.com)](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-attributes-attribute-modifier-0000001774280870#ZH-CN_TOPIC_0000001774280870__attributemodifier))