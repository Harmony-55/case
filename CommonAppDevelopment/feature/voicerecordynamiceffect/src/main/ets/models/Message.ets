import { MessageType } from '../enums/MessageType';

export interface Message {
  id: string;
  //发送者
  sender: string;
  //头像
  avatar: string;
  //消息类型
  type: number;
  //消息内容
  content: string;
}

export const messageList: Array<Message> = [
  {
    id: "1",
    sender: "friend",
    avatar: "app.media.voice_record_dynamic_effect_avatar_friend",
    type: MessageType.TEXT,
    content: "你在干嘛"
  },
  {
    id: "2",
    sender: "friend",
    avatar: "app.media.voice_record_dynamic_effect_avatar_friend",
    type: MessageType.TEXT,
    content: "？？？"
  },
  {
    id: "3",
    sender: "friend",
    avatar: "app.media.voice_record_dynamic_effect_avatar_friend",
    type: MessageType.TEXT,
    content: "要不要出去玩，好多人一起"
  },
  {
    id: "4",
    sender: "friend",
    avatar: "app.media.voice_record_dynamic_effect_avatar_friend",
    type: MessageType.TEXT,
    content: "有时间吗"
  },
  {
    id: "5",
    sender: "me",
    avatar: "app.media.voice_record_dynamic_effect_avatar_own",
    type: MessageType.TEXT,
    content: "去哪里玩"
  },{
    id: "6",
    sender: "friend",
    avatar: "app.media.voice_record_dynamic_effect_avatar_friend",
    type: MessageType.TEXT,
    content: "自驾周边游"
  }
];
