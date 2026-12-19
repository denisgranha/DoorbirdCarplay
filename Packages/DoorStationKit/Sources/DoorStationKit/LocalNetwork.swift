import Foundation

/// An IPv4 network the device is directly attached to.
struct LocalNetwork: Hashable, Sendable {
    let address: UInt32
    let netmask: UInt32

    /// Every other address of the network, limited to the surrounding /24 so
    /// that a search stays short on large networks.
    var neighbours: [StationAddress] {
        let mask = netmask | 0xFFFF_FF00
        let first = address & mask
        let last = first | ~mask
        guard last - first > 1 else { return [] }
        return (first + 1..<last)
            .filter { $0 != address }
            .compactMap(StationAddress.init(rawValue:))
    }

    /// The networks of all broadcast interfaces: Wi-Fi and Ethernet, but neither
    /// mobile data nor VPN. Interface names are not API, so they are not used.
    static func current() -> [LocalNetwork] {
        var list: UnsafeMutablePointer<ifaddrs>?
        guard getifaddrs(&list) == 0, let first = list else { return [] }
        defer { freeifaddrs(list) }

        let required = UInt32(IFF_UP | IFF_BROADCAST)
        var networks: [LocalNetwork] = []
        for interface in sequence(first: first, next: { $0.pointee.ifa_next }) {
            guard interface.pointee.ifa_flags & required == required,
                  let address = interface.pointee.ifa_addr,
                  let netmask = interface.pointee.ifa_netmask,
                  address.pointee.sa_family == sa_family_t(AF_INET)
            else { continue }

            let network = LocalNetwork(address: ipv4(address), netmask: ipv4(netmask))
            if !networks.contains(network) { networks.append(network) }
        }
        return networks
    }

    private static func ipv4(_ pointer: UnsafeMutablePointer<sockaddr>) -> UInt32 {
        pointer.withMemoryRebound(to: sockaddr_in.self, capacity: 1) {
            UInt32(bigEndian: $0.pointee.sin_addr.s_addr)
        }
    }
}
