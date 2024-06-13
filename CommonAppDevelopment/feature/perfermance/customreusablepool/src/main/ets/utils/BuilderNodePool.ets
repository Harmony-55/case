/*
 * Copyright (c) 2024 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import { BuilderNode, FrameNode, NodeController, UIContext } from '@kit.ArkUI';
import { HashMap, HashSet } from '@kit.ArkTS';

export type UpdaterCallback = (data: ESObject) => void;

export type RegisterCallback = (callback: UpdaterCallback) => void;

// 继承NodeController，创建可以复用的子组件
export class NodeItem extends NodeController {
  private callback: UpdaterCallback | null = null;

  // 注册更新回调
  public registerUpdater(callback: UpdaterCallback) {
    this.callback = callback;
  }

  update(data: ESObject) {
    // 更新数据
    if (this.callback) {
      this.callback(data);
    }
  }

  // 创建节点
  makeNode(uiContext: UIContext): FrameNode | null {
    if (!this.node) {
      this.node = new BuilderNode(uiContext);
      this.node.build(this.builder, this.data);
    } else {
      this.node.update(this.data);
      this.update(this.data);
    }

    return this.node.getFrameNode();
  }

  aboutToDisappear(): void {
    // 当页面销毁时回收组件到复用池中
    NodePool.getInstance().recycleNode(this.type, this);
  }

  public builder: WrappedBuilder<ESObject>;
  public node: BuilderNode<ESObject> | null = null;
  public data: ESObject;
  // 子组件类型，复用时会根据type查找对应的子组件使用
  public type: string;
  public id: number;
  public isUsing: boolean = true;

  constructor(builder: WrappedBuilder<ESObject>, data: ESObject, type: string) {
    super();
    this.builder = builder;
    this.data = data;
    this.type = type;
    this.id = NodePool.getInstance().getNextId();
  }
}

// 全局组件复用池
export class NodePool {
  private static instance: NodePool;
  private idGen: number;
  private nodePool: HashMap<string, Array<NodeItem>>;
  private nodeHook: HashSet<NodeItem>;

  private constructor() {
    this.nodePool = new HashMap();
    this.nodeHook = new HashSet();
    this.idGen = 0;
  }

  // 使用单例模式，用于全局管理组件复用池
  public static getInstance() {
    if (!NodePool.instance) {
      NodePool.instance = new NodePool();
    }
    return NodePool.instance;
  }

  // 获取组件ID
  public getNextId(): number {
    this.idGen += 1;
    return this.idGen;
  }

  // 根据type获取子组件，如果有则直接复用，如果没有则创建新的子组件
  public getNode(type: string, data: ESObject, builder: WrappedBuilder<ESObject>): NodeItem | undefined {
    let node: NodeItem | undefined = this.nodePool.get(type)?.pop();
    if (!node) {
      node = new NodeItem(builder, data, type);
      this.nodeHook.add(node);
    } else {
      node.data = data;
    }
    node.data.callback = (callback: UpdaterCallback) => {
      if (node) {
        node.registerUpdater(callback);
      }
    }
    return node;
  }

  // 回收子组件到复用池中
  public recycleNode(type: string, node: NodeItem) {
    let nodeArray: Array<NodeItem> = this.nodePool.get(type);
    if (!nodeArray) {
      nodeArray = new Array();
      this.nodePool.set(type, nodeArray);
    }
    nodeArray.push(node);
  }
}