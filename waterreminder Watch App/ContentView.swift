import SwiftUI

struct ContentView: View {
    // We instantiate the StateObject here to own the data lifecycle
    @StateObject private var viewModel = WaterTrackerViewModel()
    
    var body: some View {
        TabView {
            WaterButtonView(viewModel: viewModel)
            HistoryView(viewModel: viewModel)
        }
        .tabViewStyle(.verticalPage)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
