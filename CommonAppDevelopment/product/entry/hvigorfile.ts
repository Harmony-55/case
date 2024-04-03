const { getHvigorNode, hvigor } = require('@ohos/hvigor')
import { hapTasks } from '@ohos/hvigor-ohos-plugin';
import * as path from 'path';

const mModule = getHvigorNode(__filename);
const ohosPlugin = hapTasks(mModule);

let curTargetName = "default";
const config = hvigor.getExtraConfig();
const productName = config.get('product');
const mModuleName = mModule.getName();
const projectRootPath = process.cwd();
const fs = require('fs')

const entryName = '';


ohosPlugin.getNeedExecTargetServiceList().forEach(targetServices => {
    curTargetName = targetServices.getTargetData().getTargetName();
    console.log("curTargetName:" + curTargetName);

    // 根据target名字修改module.json5中的数据
    let modulePath = path.resolve(projectRootPath, `entry/src/main/module.json5`)
    let rawData = fs.readFileSync(modulePath);
    let moduleJson = JSON.parse(rawData);
    let abilities = moduleJson.module.abilities;

    if (curTargetName.startsWith('vip')) {
        findAndReplaceHmsId(abilities, './ets/entryability/EntryAbilityTest.ets');
    } else {
        findAndReplaceHmsId(abilities, './ets/entryability/EntryAbility.ets');
    }
    let data = JSON.stringify(moduleJson, null, 2);
    fs.writeFileSync(modulePath, data);

    function findAndReplaceHmsId(abilities, value) {
        for (let item of abilities) {
            item.srcEntry = value;
            break;
        }
    }
})

module.exports = {
    ohos: ohosPlugin
}

export default {
    system: hapTasks, /* Built-in plugin of Hvigor. It cannot be modified. */
    plugins: []         /* Custom plugin to extend the functionality of Hvigor. */
}

