import SwiftUI
import SwiftData

struct AlertBottomView: View {
    @Bindable var viewModel: AddSoundViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(\.self) private var environment

    var body: some View {
        VStack(spacing: 18) {
            watchPreview
            SaveButton {
                if viewModel.save(context: context, environment: environment) {
                    announce("تم الحفظ")
                    dismiss()
                }
            }
            .disabled(!viewModel.canSave)
        }
        .padding(.bottom, 16)
        .alert("تعذّر الحفظ", isPresented: $viewModel.showsSaveError) {
            Button("حسنًا", role: .cancel) { }
        }
    }

    // MARK: - شكل التنبيه على الساعة
    private var watchPreview: some View {
        HStack(spacing: 0) {
            // زر الساعة الجانبي
            Capsule()
                .fill(.black)
                .frame(width: 8, height: 40)
                .offset(y: -30)

            VStack(spacing: 10) {
                if let category = viewModel.chosenCategory {
                    CategoryImage(category: category, height: 70, photoSize: 70, symbolSize: 50)
                    Text(viewModel.title)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                } else {
                    AlertIconView(icon: viewModel.icon)
                        .font(.system(size: 42))
                    Text(viewModel.title)
                        .font(.subheadline.bold())
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
            .foregroundStyle(viewModel.color.icon)
            .frame(width: 122, height: 140)
            .background(RoundedRectangle(cornerRadius: 24).fill(viewModel.color.background))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(.black, lineWidth: 5))
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)   // معاينة بحجم الساعة
        .accessibilityElement(children: .combine)
    }
}

// البطاقات الجاهزة، تطلع أعلى الصفحة
struct AlertCategoriesView: View {
    @Bindable var viewModel: AddSoundViewModel

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityDifferentiateWithoutColor) private var noColor

    var body: some View {
        categoriesGrid
        .sheet(isPresented: $viewModel.showNewCategory) {
            NewCategoryView(existingNames: viewModel.allCategories.map(\.name),
                            onSave: { viewModel.addCategory(name: $0, photo: $1) })
                .environment(\.layoutDirection, .rightToLeft)
                .presentationDetents([.height(480)])
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - البطاقات
    private var categoriesGrid: some View {
        VStack(spacing: 14) {
            // عنوان قصير يوضح وش هذي البطاقات
            HStack(spacing: 8) {
                SectionHeader(title: "تنبيهات", icon: "square.grid.2x2.fill")
            }
            .environment(\.layoutDirection, .leftToRight)   // stays on the right
            .accessibilityAddTraits(.isHeader)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()),
                                     count: typeSize.isAccessibilitySize ? 1 : 2), spacing: 8) {
                ForEach(viewModel.allCategories, id: \.name) { category in
                    Button {
                        viewModel.selectCategory(category)
                    } label: {
                        categoryCard(category)
                    }
                    .accessibilityLabel(category.name)
                    .accessibilityAddTraits(viewModel.selectedCategory == category.name ? .isSelected : [])
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 16).fill(AppColors.cardBackground))
    }
    private func categoryCard(_ category: AlertCategory) -> some View {
        VStack(spacing: 8) {
            CategoryImage(category: category, height: 80, photoSize: 74, symbolSize: 55)

            Text(category.name)
                .font(.subheadline.bold())
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(category.foreground)
        .frame(maxWidth: .infinity)
        .frame(minHeight: 136)
        .background(RoundedRectangle(cornerRadius: 12).fill(category.background))
        .overlay {
            if viewModel.selectedCategory == category.name {
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(category.foreground, lineWidth: 3)
            }
        }
        .overlay(alignment: .topTrailing) {
            if noColor, viewModel.selectedCategory == category.name {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(category.foreground)
                    .padding(8)
                    .accessibilityHidden(true)
            }
        }
    }
}

// صورة المستخدم، أو صورة Assets، أو أيقونة بديلة
struct CategoryImage: View {
    let category: AlertCategory
    let height: CGFloat
    let photoSize: CGFloat
    let symbolSize: CGFloat

    var body: some View {
            if category.isOther {
                // زر الإضافة
                Image(systemName: "plus")
                    .font(.system(size: symbolSize, weight: .bold))
                    .frame(height: height)
            }
        else if let data = category.photo, let photo = UIImage(data: data) {
            Image(uiImage: photo)
                .resizable()
                .scaledToFill()
                .frame(width: photoSize, height: photoSize)
                .clipShape(Circle())
                .frame(height: height)
        } else if UIImage(named: category.image) != nil {
            Image(category.image)
                .resizable()
                .scaledToFit()
                .frame(height: height)
        } else {
            Image(systemName: category.symbol)
                .font(.system(size: symbolSize))
                .frame(height: height)
        }
    }
}

// زر الحفظ الزجاجي البارز
struct SaveButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: AppDesign.Spacing.small) {
                Image(systemName: "checkmark")
                Text("حفظ")
            }
            .font(.system(size: AppDesign.FontSize.regular, weight: .semibold))
            .foregroundStyle(.white)
            .frame(minWidth: 180, minHeight: 30)
        }
        .buttonStyle(.glassProminent)
        .tint(AppColors.teal)
    }
}

// يعرض الأيقونة، ومنها الحالات الخاصة
struct IconView: View {
    let name: String
    let size: CGFloat

    var body: some View {
        Group {
            if name == "door.tram" {
                HStack(alignment: .bottom, spacing: 1) {
                    Image(systemName: "door.left.hand.closed")
                    Image(systemName: "tram.fill")
                        .font(.system(size: size * 0.6))
                }
            } else if name == "mecca" {
                Image("mecca")
                    .resizable()
                    .scaledToFit()
                    .frame(width: size, height: size)
            } else {
                Image(systemName: name)
            }
        }
        .font(.system(size: size))
        .environment(\.layoutDirection, .leftToRight)
    }
}

// عنوان قصير مع أيقونة، على اليمين
struct SectionHeader: View {
    let title: String
    let icon: String

    var body: some View {
        HStack(spacing: 8) {
            Spacer()
            Text(title)
                .font(.headline)
                .foregroundStyle(AppColors.primaryText)
            Image(systemName: icon)
                .foregroundStyle(AppColors.teal)
                .accessibilityHidden(true)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityAddTraits(.isHeader)
    }
}
