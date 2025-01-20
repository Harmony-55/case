import { AppRouter } from "routermodule";
import { DialogExampleView } from "./example/components/DialogExampleView";

@AppRouter({ name: "encapsulationdialog/DialogExampleView" })
@Component
export struct MainPage {
  build() {
    DialogExampleView()
  }
}