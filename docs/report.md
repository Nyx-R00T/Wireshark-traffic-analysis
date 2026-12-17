# Traffic Analysis Report

## Setup
Two Linux network namespaces on a Linux VM, joined by a virtual Ethernet pair.
Captured on the lab client interface with tcpdump and analyzed in Wireshark.
Addresses are from the documentation range 192.0.2.0/24.

## Protocols identified
| Protocol | Layer | Observation |
|---|---|---|
| ARP | Link | Client asked for the server's MAC address |
| ICMP | Network | 4 echo requests and 4 replies |
| DNS (UDP 53) | Application | lab.test resolved to 192.0.2.20 |
| TCP | Transport | Three-way handshake and connection close |
| HTTP (TCP 80) | Application | GET / returned 200 OK |

## Findings
- HTTP is unencrypted: the request and page are readable.
- DNS queries are visible in plain text.

## Recommendations
- Use HTTPS for web traffic.
- Consider encrypted DNS where appropriate.

## What I learned
(Write this in your own words.)
- I learned how to capture live traffic with tcpdump and analyze it in Wireshark.
- Display filters such as arp, icmp, dns and http make it easy to find specific packets.
- ARP finds the MAC address of a device before IP traffic can be sent to it on a local network.
- TCP opens a connection with a three-way handshake (SYN, SYN-ACK, ACK), while DNS here used UDP with no handshake.
- HTTP and DNS were readable in plain text, which shows why encryption such as HTTPS matters.
- Capturing in an isolated lab let me share the .pcap without exposing my real network details.
