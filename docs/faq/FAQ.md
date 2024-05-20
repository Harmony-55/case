## 高频问题解答

### 环境搭建
#### 1、ENOENT：no such file or directory, open 'D:\cases-master\CommonAppDevelopment\dependencies\hvigor-ohos-pluin-4.1.2.tgz'

该问题原因是 hvigor-config.json5文件中配置文件与dependencies目录下的文件版本不匹配。  
解决办法：点击顶部工具栏的工具 -> UpgradDependencies  
![alt text](image-4.png)  
目录选定如下图：  
![alt text](image.png)  
点击 'Upgrade'后可解决

#### 2、案例如何适配4.1版本的IDE?
当前的案例适配为5.0.3.200版本的IDE, 使用 4.1.3.700版本的IDE 案例不能正常运行。  
解决方法：  
build-profile.json5文中修改配置如下图：  
![alt text](image-2.png)  
hvigor-config.json5文件中修改配置如下图：  
![alt text](image-3.png)
#### 3、案例适配5.0.3.300版本的IDE?

5.0.3.300版本的IDE与之前版本的IDE都不兼容，需参考如下链接进行适配：  
https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/ide-integrated-project-migration-0000001900435341-V5


### 案例相关
#### 1、如何将开发案例放入自己的构建的项目
当前工程的每一个案例都是一个Har包。如果需要将开发案例放入自己的项目，可在本地以Har包的形式引用，相关的配置项需要根据项目自行修改适配。

可参考如下链接：
https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V5/arkts-dynamic-import-V5











