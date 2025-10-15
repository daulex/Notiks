//
//  PhotoGalleryView.swift
//  Notiks
//
//  Created by kg on 15/10/2025.
//

import SwiftUI

struct PhotoGallery: View {
    let photos: [String]?

    @State private var showFullScreen = false
    @State private var selectedImageIndex = 0

    var body: some View {
        if let photos = photos, !photos.isEmpty {
            VStack(alignment: .leading) {
                Text("Photos")
                    .font(.headline)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(photos.enumerated()), id: \.offset) { index, photoName in
                            Image(photoName)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 120, height: 80)
                                .clipped()
                                .cornerRadius(10)
                                .shadow(radius: 3)
                                .onTapGesture {
                                    selectedImageIndex = index
                                    showFullScreen = true
                                }
                        }
                    }
                }
                .fullScreenCover(isPresented: $showFullScreen) {
                    FullScreenImageViewer(images: photos, currentIndex: $selectedImageIndex, isPresented: $showFullScreen)
                }
            }
            .padding(.vertical)
        } else {
            EmptyView()
        }
    }
}

struct FullScreenImageViewer: View {
    let images: [String]
    @Binding var currentIndex: Int
    @Binding var isPresented: Bool

    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0

    @State private var offsetY: CGFloat = 0
    @State private var isDraggingVertically = false

    @State private var imageOffset: CGSize = .zero
    @State private var lastImageOffset: CGSize = .zero

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Color.black.edgesIgnoringSafeArea(.all)

            TabView(selection: $currentIndex) {
                ForEach(0..<images.count, id: \.self) { index in
                    GeometryReader { geo in
                        let baseImage = Image(images[index])
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .scaleEffect(scale)
                            .offset(imageOffset)
                            .frame(width: geo.size.width, height: geo.size.height)
                            .animation(.easeOut, value: offsetY)
                            .animation(.easeOut, value: imageOffset)
                            .onTapGesture(count: 2) {
                                withAnimation {
                                    if scale > 1 {
                                        scale = 1
                                        imageOffset = .zero
                                        lastImageOffset = .zero
                                    } else {
                                        scale = 2
                                    }
                                }
                            }

                        if scale > 1 {
                            baseImage
                                .highPriorityGesture(
                                    DragGesture()
                                        .onChanged { value in
                                            imageOffset = CGSize(
                                                width: lastImageOffset.width + value.translation.width,
                                                height: lastImageOffset.height + value.translation.height
                                            )
                                        }
                                        .onEnded { _ in
                                            lastImageOffset = imageOffset
                                        }
                                )
                        } else {
                            baseImage
                        }
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .automatic))
            .offset(y: offsetY)
            .gesture(
                DragGesture(minimumDistance: 10)
                    .onChanged { value in
                        guard scale == 1 else { return }

                        if !isDraggingVertically {
                            if abs(value.translation.height) > abs(value.translation.width) {
                                isDraggingVertically = true
                            }
                        }

                        if isDraggingVertically {
                            offsetY = value.translation.height
                        }
                    }
                    .onEnded { value in
                        guard isDraggingVertically else { return }

                        if abs(value.translation.height) > 150 {
                            isPresented = false
                        } else {
                            withAnimation {
                                offsetY = 0
                            }
                        }

                        isDraggingVertically = false
                    }
            )

            Button(action: {
                isPresented = false
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.white)
                    .padding()
            }
        }
    }
}


#Preview {
    PhotoGallery(photos: ["ph1", "ph2", "ph1", "ph2", "ph1"])
}

