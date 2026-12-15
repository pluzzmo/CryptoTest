import Charts
import SwiftUI

struct CryptoFeatureView: View {
    @Bindable var viewModel: CryptoFeatureViewModel

    var body: some View {
        VStack {
            Picker("Data", selection: $viewModel.metric) {
                ForEach(CryptoFeatureViewModel.Metric.allCases) { metric in
                    Text(metric.rawValue).tag(metric)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            content
                .frame(maxHeight: .infinity)
        }
        .navigationTitle(viewModel.id.capitalized)
        // Runs on appear, on each segment change and on Retry; a new run cancels the previous one.
        .task(id: LoadKey(metric: viewModel.metric, attempt: viewModel.attempt)) { await viewModel.load() }
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.state {
        case .idle, .loading:
            ProgressView()
        case .loaded(let coin):
            chart(viewModel.metric.values(in: coin))
        case .failed(let error):
            ContentUnavailableView {
                Label("Something went wrong", systemImage: "exclamationmark.triangle")
            } description: {
                Text(error.message)
            } actions: {
                Button("Retry") { viewModel.retry() }
            }
        }
    }

    private func chart(_ values: [Price]) -> some View {
        VStack(alignment: .leading) {
            if let last = values.last {
                Text(last.value, format: valueFormat)
                    .font(.largeTitle.bold())
            }
            Chart(values, id: \.date) { point in
                LineMark(x: .value("Time", point.date), y: .value(viewModel.metric.rawValue, point.value))
            }
            .chartYScale(domain: .automatic(includesZero: false))
            .chartYAxis { AxisMarks(format: FloatingPointFormatStyle<Double>.number.notation(.compactName)) }
        }
        .padding()
    }

    private var valueFormat: FloatingPointFormatStyle<Double>.Currency {
        let currency = FloatingPointFormatStyle<Double>.Currency(code: "USD")
        return viewModel.metric == .price ? currency : currency.notation(.compactName)
    }
}

private struct LoadKey: Hashable {
    let metric: CryptoFeatureViewModel.Metric
    let attempt: Int
}

private extension CoinError {
    var message: String {
        switch self {
        case .offline: "You appear to be offline."
        case .notFound: "This coin could not be found."
        case .rateLimited: "Too many requests. Try again in a minute."
        case .unknown: "Something unexpected happened."
        }
    }
}
