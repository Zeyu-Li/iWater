import SwiftUI

struct WaterButtonView: View {
    @ObservedObject var viewModel: WaterTrackerViewModel
    
    /**
     * There is a transition to the other icon
     */
    var body: some View {
        VStack {
            Button(
                action: {
                viewModel.addLog()
            }) {
                ZStack {
                    // --- Icon 1: The Watering Can ---
                    // Shows only if NOT watered today
                    Image(systemName: "drop.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                        .foregroundColor(.white)
                        .opacity(viewModel.isWateredToday ? 0.0 : 1.0)
                        .scaleEffect(viewModel.isWateredToday ? 0.5 : 1.0)
                    
                    // --- Icon 2: The Success Checkmark ---
                    // Shows (and persists) if watered today
                    Image(systemName: "checkmark.circle.fill")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 80, height: 80)
                        .foregroundColor(.white)
                        .opacity(viewModel.isWateredToday ? 1.0 : 0.0)
                        .scaleEffect(viewModel.isWateredToday ? 1.0 : 0.5)
                }
            }
            .buttonStyle(.borderless)
            .padding()
            .background(
                Circle()
                    // Green if done today, Cyan if waiting
                    .fill(viewModel.isWateredToday ? Color.green.gradient : Color.cyan.gradient)
                    .frame(width: 140, height: 140)
                    .shadow(radius: 5)
            )
            .disabled(viewModel.isWateredToday)
        }
    }
}

struct WaterButtonView_Previews: PreviewProvider {
    static var previews: some View {
        WaterButtonView(viewModel: WaterTrackerViewModel())
    }
}
