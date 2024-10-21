import { AppRouter } from "@ohos/dynamicsrouter";
import { CardSwiperAnimationComponent } from "./components/mainpage/CardSwiper";

@AppRouter({ name: "cardswiperanimation/CardSwiperAnimation" })
@Component
export struct CardSwiperAnimation{
  build() {
    CardSwiperAnimationComponent()
  }
}