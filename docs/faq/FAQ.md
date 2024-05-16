### 环境搭建
##### 1、ENOENT：no such file or directory, open 'D:\cases-master\CommonAppDevelopment\dependencies\hvigor-ohos-pluin-4.1.2.tgz'

该问题原因是 hvigor-config.json5文件中配置文件与dependencies目录下的文件版本不匹配。  
解决办法：点击Tools -> UpgradDependencies 目录选定如下图：  
![alt text](image.png)  
点击 'Upgrade'后可解决

##### 2、Error, Cannot find Module 'index.js'

该问题可通过重新拉取代码仓的代码解决

### 案例相关
#### 1、如何将范例代码放入自己的构建的项目
当前工程的每一个范例都是一个Har包。如果需要将范例放入自己的项目，可在本地以Har包的形式引用，相关的配置项需要根据项目自行修改适配。

可参考如下链接：
https://developer.huawei.com/consumer/cn/doc/harmonyos-guides-V2/creating_har_api9-0000001518082393-V2