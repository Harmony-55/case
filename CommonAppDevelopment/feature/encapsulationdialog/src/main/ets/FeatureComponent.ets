import { AppRouter } from "routermodule";
import { DialogExampleView } from "./example/components/DialogExampleView";

@AppRouter({ name: "encapsulationdialog/DialogExample" })
@Component
export struct DialogExample {
  build() {
    DialogExampleView()
  }
}