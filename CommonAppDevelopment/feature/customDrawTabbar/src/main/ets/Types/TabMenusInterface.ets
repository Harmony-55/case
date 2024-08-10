export interface TabMenusInterface {
  text: string,
  image?: PixelMap | ResourceStr | DrawableDescriptor,
  selectImage?: PixelMap | ResourceStr | DrawableDescriptor
  TabsSelectFontColor?: Color | number | string | Resource
  TabsFontColor?: Color | number | string | Resource
}
export interface TabMenusInterface_IRequired extends TabMenusInterface {
  image: PixelMap | ResourceStr | DrawableDescriptor; // 现在这个字段是必需的
}