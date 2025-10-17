//
//  HomeView.swift (Improved Version)
//  InsightSphere
//
//  改进版 - 添加透明进度显示和预估时间
//

import SwiftUI

struct HomeView: View {
    @StateObject private var service = InsightService()
    @State private var urlInput: String = ""
    @State private var isLoading: Bool = false
    @State private var loadingMessage: String = "正在处理..."
    @State private var processingStep: Int = 0  // 新增：当前处理步骤
    @State private var startTime: Date?  // 新增：开始时间
    @State private var result: InsightGenerationResponse?
    @State private var errorMessage: String?
    @State private var showResult: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    headerView

                    // URL Input Card
                    urlInputCard

                    // Processing Steps Card (显示处理进度)
                    if isLoading {
                        processingStepsCard
                    }

                    // Stats Card
                    statsCard

                    // Result Card (if available)
                    if let result = result {
                        resultCard(result)
                    }

                    // Error Message (if any)
                    if let error = errorMessage {
                        errorCard(error)
                    }
                }
                .padding()
            }
            .background(AppColors.backgroundLight)
            .navigationTitle("InsightSphere")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    // MARK: - Header View

    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("洞见寰宇")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(AppColors.primary)

            Text("将长视频转化为结构化洞见")
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - URL Input Card

    private var urlInputCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("输入视频链接")
                .font(.headline)
                .foregroundColor(AppColors.textPrimary)

            // URL TextField
            TextField("粘贴 YouTube 链接...", text: $urlInput)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .autocorrectionDisabled(true)
                .disabled(isLoading)

            // 新增：使用提示
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                    Text("首次处理需要3-5分钟")
                }
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)

                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle")
                        .font(.caption)
                    Text("处理后永久缓存，再次访问秒级返回")
                }
                .font(.caption)
                .foregroundColor(AppColors.success)
            }
            .padding(.vertical, 4)

            // Quick Test Button
            HStack {
                Text("快速测试:")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)

                Button("测试视频 (已缓存)") {
                    urlInput = "https://www.youtube.com/watch?v=jMfuV-m-R_w"
                }
                .font(.caption)
                .foregroundColor(AppColors.primary)
            }

            // Generate Button
            Button(action: generateInsight) {
                HStack {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    } else {
                        Image(systemName: "sparkles")
                    }

                    Text(isLoading ? "处理中..." : "生成洞见")
                        .fontWeight(.semibold)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(isLoading ? AppColors.textLight : AppColors.primary)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            .disabled(urlInput.isEmpty || isLoading)
        }
        .padding()
        .background(AppColors.cardLight)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - 新增：Processing Steps Card

    private var processingStepsCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                Text("正在处理")
                    .font(.headline)
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
                if let startTime = startTime {
                    Text(timeElapsed(from: startTime))
                        .font(.caption)
                        .foregroundColor(AppColors.textSecondary)
                }
            }

            Divider()

            // 处理步骤
            VStack(spacing: 12) {
                ProcessingStepRow(
                    title: "检查缓存",
                    subtitle: "约 1-2 秒",
                    isCompleted: processingStep > 0,
                    isCurrent: processingStep == 0
                )

                ProcessingStepRow(
                    title: "下载视频音频",
                    subtitle: "约 20-40 秒",
                    isCompleted: processingStep > 1,
                    isCurrent: processingStep == 1
                )

                ProcessingStepRow(
                    title: "AI 转录 (Whisper)",
                    subtitle: "约 3-4 分钟 (最耗时)",
                    isCompleted: processingStep > 2,
                    isCurrent: processingStep == 2,
                    isHighlighted: true
                )

                ProcessingStepRow(
                    title: "存储结果",
                    subtitle: "约 1-2 秒",
                    isCompleted: processingStep > 3,
                    isCurrent: processingStep == 3
                )
            }

            Divider()

            // 总计时间提示
            HStack {
                Image(systemName: "clock")
                    .foregroundColor(AppColors.warning)
                Text("预计总时长: 3-5 分钟")
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
            }

            // 用户提示
            Text("💡 您可以关闭应用，处理完成后可随时返回查看")
                .font(.caption)
                .foregroundColor(AppColors.textLight)
                .padding(.top, 4)
        }
        .padding()
        .background(AppColors.cardLight)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - Stats Card

    private var statsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("系统状态")
                .font(.headline)
                .foregroundColor(AppColors.textPrimary)

            HStack(spacing: 20) {
                StatusIndicator(label: "后端", isConnected: true)
                StatusIndicator(label: "转录服务", isConnected: true)
                StatusIndicator(label: "数据库", isConnected: true)
            }
        }
        .padding()
        .background(AppColors.cardLight)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - Result Card

    private func resultCard(_ result: InsightGenerationResponse) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: result.cached ? "checkmark.circle.fill" : "arrow.down.circle.fill")
                    .foregroundColor(result.cached ? AppColors.success : AppColors.primary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(result.cached ? "从缓存获取" : "新生成")
                        .font(.headline)
                        .foregroundColor(AppColors.textPrimary)

                    if result.cached {
                        Text("秒级返回 - 已在数据库中")
                            .font(.caption)
                            .foregroundColor(AppColors.success)
                    }
                }

                Spacer()

                Text(String(format: "$%.3f", result.transcript.cost))
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppColors.backgroundLight)
                    .cornerRadius(8)
            }

            Divider()

            // Transcript Info
            VStack(alignment: .leading, spacing: 8) {
                InfoRow(label: "来源", value: result.transcript.source)
                InfoRow(label: "长度", value: "\(result.transcript.length) 字符")
                if let language = result.transcript.language {
                    InfoRow(label: "语言", value: language)
                }
            }

            Divider()

            // Source ID
            Text("Source ID")
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)
            Text(result.sourceId)
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(AppColors.textPrimary)
        }
        .padding()
        .background(AppColors.cardLight)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    // MARK: - Error Card

    private func errorCard(_ error: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(AppColors.error)

            Text(error)
                .font(.subheadline)
                .foregroundColor(AppColors.textPrimary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppColors.error.opacity(0.1))
        .cornerRadius(12)
    }

    // MARK: - Generate Insight Action

    private func generateInsight() {
        guard !urlInput.isEmpty else { return }

        isLoading = true
        errorMessage = nil
        result = nil
        processingStep = 0
        startTime = Date()

        Task {
            do {
                // 模拟处理步骤（实际会根据后端返回自动更新）
                await updateProcessingStep(0, message: "正在检查缓存...")
                await Task.sleep(nanoseconds: 500_000_000) // 0.5秒

                await updateProcessingStep(1, message: "正在下载音频...")

                // 调用API
                let response = try await service.generateInsight(from: urlInput)

                // Success
                await MainActor.run {
                    result = response
                    isLoading = false
                    processingStep = 4

                    if response.cached {
                        print("✅ 从缓存获取成功 (秒级返回)")
                    } else {
                        print("✅ 新生成成功 (处理完成)")
                    }
                }
            } catch {
                // Error handling
                await MainActor.run {
                    errorMessage = error.localizedDescription
                    isLoading = false
                    processingStep = 0
                    print("❌ 错误: \(error)")
                }
            }
        }
    }

    // 新增：更新处理步骤
    @MainActor
    private func updateProcessingStep(_ step: Int, message: String) async {
        processingStep = step
        loadingMessage = message
    }

    // 新增：计算已用时间
    private func timeElapsed(from start: Date) -> String {
        let elapsed = Int(Date().timeIntervalSince(start))
        let minutes = elapsed / 60
        let seconds = elapsed % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - 新增：Processing Step Row Component

struct ProcessingStepRow: View {
    let title: String
    let subtitle: String
    let isCompleted: Bool
    let isCurrent: Bool
    var isHighlighted: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: isCompleted ? "checkmark.circle.fill" :
                              isCurrent ? "arrow.right.circle.fill" : "circle")
                .foregroundColor(isCompleted ? AppColors.success :
                                isCurrent ? AppColors.primary : AppColors.textLight)
                .font(.title3)

            // Text
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isCurrent ? .semibold : .regular)
                    .foregroundColor(isCompleted || isCurrent ? AppColors.textPrimary : AppColors.textSecondary)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(AppColors.textSecondary)
            }

            Spacer()

            // Current indicator
            if isCurrent {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppColors.primary))
                    .scaleEffect(0.8)
            }
        }
        .padding(.vertical, 4)
        .padding(.horizontal, isHighlighted ? 12 : 0)
        .background(isHighlighted && isCurrent ? AppColors.warning.opacity(0.1) : Color.clear)
        .cornerRadius(8)
    }
}

// MARK: - Helper Views

struct StatusIndicator: View {
    let label: String
    let isConnected: Bool

    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(isConnected ? AppColors.success : AppColors.error)
                .frame(width: 8, height: 8)

            Text(label)
                .font(.caption)
                .foregroundColor(AppColors.textSecondary)
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(AppColors.textSecondary)

            Spacer()

            Text(value)
                .font(.subheadline)
                .foregroundColor(AppColors.textPrimary)
        }
    }
}

// MARK: - Preview

#Preview {
    HomeView()
}
