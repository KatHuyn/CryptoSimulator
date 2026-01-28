//
//  LoginView.swift
//  CryptoSimulator
//
//  Man hinh dang nhap
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email = ""
    @State private var password = ""
    @State private var showRegister = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Mau nen gradient
                LinearGradient(
                    colors: [Color.purple.opacity(0.8), Color.blue.opacity(0.6)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 25) {
                    Spacer()
                    
                    // Logo va tieu de
                    VStack(spacing: 10) {
                        Image(systemName: "bitcoinsign.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.white)
                        
                        Text("Crypto Simulator")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                        
                        Text("Mo phong dau tu tien ao")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    // Form dang nhap
                    VStack(spacing: 16) {
                        // Email
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.gray)
                            TextField("Email", text: $email)
                                .foregroundColor(.black)
                                .autocapitalization(.none)
                                .keyboardType(.emailAddress)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        
                        // Mat khau
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.gray)
                            SecureField("Mat khau", text: $password)
                                .foregroundColor(.black)
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        
                        // Thong bao loi
                        if let error = authVM.errorMessage {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                        }
                        
                        // Nut dang nhap
                        Button {
                            Task {
                                await authVM.signIn(email: email, password: password)
                            }
                        } label: {
                            HStack {
                                if authVM.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("Dang Nhap")
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                        }
                        .disabled(authVM.isLoading || email.isEmpty || password.isEmpty)
                    }
                    .padding(.horizontal, 30)
                    
                    Spacer()
                    
                    // Link dang ky
                    HStack {
                        Text("Chua co tai khoan?")
                            .foregroundColor(.white.opacity(0.8))
                        Button {
                            showRegister = true
                        } label: {
                            Text("Dang ky ngay")
                                .fontWeight(.bold)
                        }
                        .foregroundColor(.white)
                    }
                    .padding(.bottom, 30)
                }
            }
            .background(
                NavigationLink(destination: RegisterView(), isActive: $showRegister) {
                    EmptyView()
                }
            )
            .navigationViewStyle(.stack)
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .environmentObject(AuthViewModel())
    }
}
