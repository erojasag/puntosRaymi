//
//  CustomerListView.swift
//  puntosRaymi
//
//  Created by Emanuel Rojas on 4/10/26.
//

import SwiftUI
import SwiftData

struct CustomerListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Customer.name) private var customers: [Customer]
    @State private var searchText = ""
    @State private var showingAddCustomer = false

    var filteredCustomers: [Customer] {
        if searchText.isEmpty { return customers }
        return customers.filter {
            $0.name.localizedCaseInsensitiveContains(searchText) ||
            $0.phone.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.white.ignoresSafeArea()

                VStack(spacing: 0) {
                    headerView
                    searchBar
                    statsRow
                    if filteredCustomers.isEmpty {
                        emptyState
                    } else {
                        customerList
                    }
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showingAddCustomer) {
                AddCustomerView()
            }
        }
    }

    private var headerView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("puntosRaymi")
                    .font(.title.bold())
                    .foregroundColor(.appRed)
                Text("Loyalty Points Tracker")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            Button(action: { showingAddCustomer = true }) {
                Image(systemName: "person.badge.plus")
                    .font(.title2)
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.appRed)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal)
        .padding(.top)
        .padding(.bottom, 8)
    }

    private var searchBar: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            TextField("Search customers...", text: $searchText)
        }
        .padding(10)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal)
        .padding(.bottom, 12)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            statCard(title: "Customers", value: "\(customers.count)", icon: "person.2.fill")
            statCard(
                title: "Total Points",
                value: "\(customers.reduce(0) { $0 + $1.totalPoints })",
                icon: "star.fill"
            )
        }
        .padding(.horizontal)
        .padding(.bottom, 12)
    }

    private func statCard(title: String, value: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.appRed)
                .font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.headline.bold())
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
        }
        .padding(12)
        .background(Color.appLightRed)
        .cornerRadius(12)
    }

    private var customerList: some View {
        List(filteredCustomers) { customer in
            NavigationLink(destination: CustomerDetailView(customer: customer)) {
                CustomerRowView(customer: customer)
            }
            .listRowBackground(Color.white)
            .listRowSeparatorTint(Color(UIColor.systemGray5))
        }
        .listStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "person.3.fill")
                .font(.system(size: 60))
                .foregroundColor(Color.appRed.opacity(0.3))
            Text(searchText.isEmpty ? "No customers yet" : "No results found")
                .font(.title3.bold())
                .foregroundColor(.gray)
            if searchText.isEmpty {
                Button("Add First Customer") { showingAddCustomer = true }
                    .buttonStyle(.borderedProminent)
                    .tint(.appRed)
            }
            Spacer()
        }
    }
}

struct CustomerRowView: View {
    let customer: Customer

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color.appRed)
                    .frame(width: 48, height: 48)
                Text(customer.initials.isEmpty ? "?" : customer.initials)
                    .font(.headline.bold())
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(customer.name)
                    .font(.headline)
                    .foregroundColor(.black)
                if !customer.phone.isEmpty {
                    Text(customer.phone)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text("\(customer.totalPoints)")
                    .font(.title3.bold())
                    .foregroundColor(.appRed)
                Text("pts")
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
        }
        .padding(.vertical, 4)
    }
}
