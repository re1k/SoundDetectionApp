import SwiftUI
import PhotosUI
import Observation

@MainActor
@Observable
final class NewCategoryViewModel {
    var name = ""
    var photoData: Data?
    var pickedItem: PhotosPickerItem?
    var showPicker = false

    private let existingNames: [String]

    init(existingNames: [String]) {
        self.existingNames = existingNames
    }

    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var isDuplicate: Bool { existingNames.contains(trimmedName) }

    // ما يصير حفظ إلا باسم غير مكرر وصورة
    var canSave: Bool {
        !trimmedName.isEmpty && !isDuplicate && photoData != nil
    }

    // نحمل الصورة اللي اختارها المستخدم
    func loadPhoto() async {
        if let data = try? await pickedItem?.loadTransferable(type: Data.self) {
            photoData = data
        }
    }
}

// MARK: - البوب أب: تصنيف جديد
struct NewCategoryView: View {
    let onSave: (String, Data) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: NewCategoryViewModel

    private let teal = AppColors.teal

    init(existingNames: [String], onSave: @escaping (String, Data) -> Void) {
        self.onSave = onSave
        _viewModel = State(initialValue: NewCategoryViewModel(existingNames: existingNames))
    }

    var body: some View {
        VStack(spacing: 18) {
            topBar
            photoButton
            nameField

            if viewModel.isDuplicate {
                Label("هذا الاسم موجود", systemImage: "exclamationmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            SaveButton(action: save)
                .disabled(!viewModel.canSave)

            Spacer()
        }
        .padding(.horizontal, 24)
        .padding(.top, 28)
        .background(AppColors.background.ignoresSafeArea())
        .photosPicker(isPresented: $viewModel.showPicker,
                      selection: $viewModel.pickedItem,
                      matching: .images)
        .onChange(of: viewModel.isDuplicate) { _, duplicate in
            if duplicate { announce("هذا الاسم موجود") }
        }
        .task(id: viewModel.pickedItem) {
            await viewModel.loadPhoto()
        }
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.headline)
                    .foregroundStyle(AppColors.primaryText)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.glass)
            .buttonBorderShape(.circle)
            .accessibilityLabel("إغلاق")

            Spacer()
            Text("تصنيف جديد").font(.headline)
            Spacer()

            Button(action: save) {
                Image(systemName: "checkmark")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 30, height: 30)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .tint(teal)
            .disabled(!viewModel.canSave)
            .accessibilityLabel("حفظ")
        }
    }

    private var photoButton: some View {
        Button {
            viewModel.showPicker = true
        } label: {
            VStack(spacing: 10) {
                if let data = viewModel.photoData, let photo = UIImage(data: data) {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 110, height: 110)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                } else {
                    Image(systemName: "photo.badge.plus")
                        .font(.system(size: 70))
                        .foregroundStyle(teal)
                }
                Text(viewModel.photoData == nil ? "إضافة صورة" : "تغيير الصورة")
                    .font(.subheadline.bold())
                    .foregroundStyle(AppColors.title)
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 180)
            .background(RoundedRectangle(cornerRadius: 14).fill(AppColors.cardBackground))
            .shadow(color: .black.opacity(0.06), radius: 8)
        }
    }

    private var nameField: some View {
        HStack(spacing: 12) {
            Text("الاسم").font(.subheadline.bold())
            TextField("مثال: الجد", text: $viewModel.name)
                .accessibilityLabel("اسم التصنيف")
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 46)
        .background(RoundedRectangle(cornerRadius: 14).fill(AppColors.cardBackground))
        .shadow(color: .black.opacity(0.06), radius: 8)
    }

    private func save() {
        guard viewModel.canSave, let photoData = viewModel.photoData else { return }
        onSave(viewModel.trimmedName, photoData)
        dismiss()
    }
}
