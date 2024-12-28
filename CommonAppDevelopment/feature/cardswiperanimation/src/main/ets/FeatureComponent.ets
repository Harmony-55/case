import { AppRouter } from "routermodule";
import { CardSwiperAnimationComponent } from "./components/mainpage/CardSwiper";

@AppRouter({ name: "cardswiperanimation/CardSwiperAnimation" })
@Component
export struct CardSwiperAnimation{
  build() {
    CardSwiperAnimationComponent()
  }
}