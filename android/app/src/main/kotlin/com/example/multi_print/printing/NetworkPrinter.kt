package com.example.multi_print.printing

import android.util.Log
import java.io.*
import java.net.*
import java.util.concurrent.*

class NetworkPrinter {
    companion object {
        private const val TAG = "NetworkPrinter"
        private const val DEFAULT_PORT = 9100
        private const val DEFAULT_TIMEOUT = 5000 // 5 seconds
        
        /**
         * Print file to network printer using raw TCP/IP
         */
        fun printToNetworkPrinter(
            printerIP: String,
            port: Int = DEFAULT_PORT,
            fileData: ByteArray,
            fileType: String,
            fileName: String,
            timeout: Int = DEFAULT_TIMEOUT
        ): Boolean {
            try {
                Log.d(TAG, "Printing to network printer: $printerIP:$port")
                
                // Create socket connection
                val socket = Socket()
                val socketAddress = InetSocketAddress(printerIP, port)
                
                // Connect with timeout
                socket.connect(socketAddress, timeout)
                socket.soTimeout = timeout
                
                // Send print data
                val outputStream = socket.getOutputStream()
                outputStream.write(fileData)
                outputStream.flush()
                
                // Close connection
                outputStream.close()
                socket.close()
                
                Log.d(TAG, "Successfully printed to $printerIP:$port")
                return true
            } catch (e: Exception) {
                Log.e(TAG, "Failed to print to $printerIP:$port", e)
                return false
            }
        }
        
        /**
         * Check if network printer is reachable
         */
        fun isPrinterReachable(
            printerIP: String,
            port: Int = DEFAULT_PORT,
            timeout: Int = DEFAULT_TIMEOUT
        ): Boolean {
            return try {
                val socket = Socket()
                val socketAddress = InetSocketAddress(printerIP, port)
                socket.connect(socketAddress, timeout)
                socket.close()
                true
            } catch (e: Exception) {
                Log.d(TAG, "Printer $printerIP:$port is not reachable", e)
                false
            }
        }
        
        /**
         * Discover network printers using simple port scanning
         */
        fun discoverNetworkPrinters(
            networkSegment: String,
            port: Int = DEFAULT_PORT,
            timeout: Int = DEFAULT_TIMEOUT,
            protocols: List<String> = listOf("IPP", "Raw")
        ): List<Map<String, Any>> {
            val printers = mutableListOf<Map<String, Any>>()
            
            try {
                Log.d(TAG, "Discovering network printers on $networkSegment")
                
                // Create a thread pool for concurrent scanning
                val executor = Executors.newFixedThreadPool(20)
                val futures = mutableListOf<Future<*>>()
                
                // Scan common printer IP range (xxx.xxx.xxx.1-254)
                for (i in 1..254) {
                    val ip = "$networkSegment.$i"
                    
                    val future = executor.submit {
                        if (isPrinterReachable(ip, port, timeout)) {
                            val printerInfo = mapOf(
                                "id" to "printer_$ip",
                                "name" to "Network Printer ($ip)",
                                "ipAddress" to ip,
                                "port" to port,
                                "model" to "Unknown Network Printer",
                                "protocol" to "Raw",
                                "isReachable" to true
                            )
                            synchronized(printers) {
                                printers.add(printerInfo)
                            }
                            Log.d(TAG, "Found printer at $ip:$port")
                        }
                    }
                    futures.add(future)
                }
                
                // Wait for all scans to complete
                for (future in futures) {
                    try {
                        future.get(10, TimeUnit.SECONDS)
                    } catch (e: Exception) {
                        // Ignore timeout exceptions
                    }
                }
                
                executor.shutdown()
                
                Log.d(TAG, "Found ${printers.size} network printers")
            } catch (e: Exception) {
                Log.e(TAG, "Error discovering network printers", e)
            }
            
            return printers
        }
        
        /**
         * Get local network information to determine network segment
         */
        fun getLocalNetworkInfo(): Map<String, String> {
            val networkInfo = mutableMapOf<String, String>()
            
            try {
                // Get all network interfaces
                val networkInterfaces = NetworkInterface.getNetworkInterfaces()
                while (networkInterfaces.hasMoreElements()) {
                    val networkInterface = networkInterfaces.nextElement()
                    
                    // Skip loopback and disabled interfaces
                    if (networkInterface.isLoopback || !networkInterface.isUp) {
                        continue
                    }
                    
                    // Get IP addresses for this interface
                    val addresses = networkInterface.inetAddresses
                    while (addresses.hasMoreElements()) {
                        val address = addresses.nextElement()
                        
                        // Only process IPv4 addresses
                        if (address is Inet4Address) {
                            val ip = address.hostAddress
                            if (ip != null && !ip.startsWith("127.")) {
                                networkInfo["ipAddress"] = ip
                                
                                // Extract network segment (e.g., 192.168.1.100 -> 192.168.1)
                                val parts = ip.split(".")
                                if (parts.size == 4) {
                                    networkInfo["networkSegment"] = "${parts[0]}.${parts[1]}.${parts[2]}"
                                }
                                break
                            }
                        }
                    }
                    
                    if (networkInfo.isNotEmpty()) {
                        break
                    }
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error getting local network info", e)
            }
            
            return networkInfo
        }
    }
}