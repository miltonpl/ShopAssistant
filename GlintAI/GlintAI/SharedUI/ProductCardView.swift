import SwiftUI

// 📦 Reusable Product Card Component
struct ProductCardView: View {
    let product: Product
    var onAddToCart: ((Product) -> Void)? = nil
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Placeholder Image Slot
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.systemGray5))
                .frame(height: 90)
                .overlay(
                    Image(systemName: "cart.badge.questionmark")
                        .foregroundColor(.secondary)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(product.name)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(product.category)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                
                Text(String(format: "$%.2f", product.price))
                    .font(.footnote)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
                    .padding(.top, 2)
            }
            
            Button(action: {
                onAddToCart?(product)
            }) {
                Text("Add to Cart")
                    .font(.caption)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(Color.yellow)
                    .foregroundColor(.black)
                    .cornerRadius(6)
            }
            .padding(.top, 4)
        }
        .padding(10)
        .frame(width: 150)
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
    }
}
