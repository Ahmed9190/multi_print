# User Guide

## Getting Started

### Installation

#### Windows
1. Download the Windows installer from the releases page
2. Run the installer and follow the setup wizard
3. Launch the application from the Start menu

#### Android
1. Download the APK file from the releases page
2. Enable "Install from unknown sources" in your device settings
3. Open the downloaded APK file and follow the installation prompts
4. Launch the app from your app drawer

### First Launch

When you first launch the application, you'll see the main dashboard with options to:
- Select files for printing
- Configure printers
- View the print queue

## Printer Configuration

### Discovering Printers

1. Tap the gear icon in the top right corner to open printer configuration
2. Tap "Discover Printers" to automatically find network printers
3. Wait for the discovery process to complete
4. Select the printers you want to use by checking the checkboxes

### Adding Printers Manually

If automatic discovery doesn't find your printers:
1. Tap the "+" button in the printer configuration screen
2. Enter the printer details:
   - Printer Name: A descriptive name for the printer
   - IP Address: The network IP address of the printer
   - Port: The port number (usually 9100 for most network printers)
   - Model: The printer model (optional)
3. Tap "Add" to save the printer configuration

### Managing Printers

- **Selecting Printers**: Check the box next to each printer you want to use
- **Removing Printers**: Tap the trash can icon next to a printer to remove it
- **Selecting All**: Tap "Select All" to choose all discovered printers
- **Clearing Selection**: Tap "Clear Selection" to deselect all printers

## Printing Files

### Selecting Files

The method for selecting files depends on your platform:

#### Windows
- Files can be sent to the application through the HTTP server
- The server listens on port 8080 by default
- Send files using HTTP POST requests to `http://[device-ip]:8080/upload`

#### Android
- Use the system file picker to select files
- Share files from other applications directly to this app
- Supported file types: PDF, JPG, PNG

### File Processing

1. After selecting a file, the application will validate and process it
2. Images are automatically converted to PDF format for consistent printing
3. PDF files are sent directly to the printers
4. The print job is added to the queue

### Print Queue

1. View the print queue by tapping the queue icon on the main dashboard
2. See the status of each print job (pending, printing, completed, failed)
3. Cancel pending jobs by tapping the cancel button
4. View detailed status for each printer in a multi-printer job

## Monitoring and Troubleshooting

### Print Job Status

Each print job shows:
- File name
- Number of printers
- Status for each printer
- Retry count for failed jobs
- Time of last attempt

### Error Handling

Common error messages and solutions:

1. **"No printers selected"**: Go to printer configuration and select at least one printer
2. **"Failed to discover printers"**: 
   - Check network connectivity
   - Verify printers are powered on
   - Try adding printers manually
3. **"Print job failed"**: 
   - Check printer status and connectivity
   - Verify the printer has paper and ink
   - The job will automatically retry

### Retry Mechanism

- Failed print jobs are automatically retried
- Retry intervals increase exponentially (1s, 2s, 4s, 8s, etc.)
- Maximum of 5 retry attempts per job
- Failed jobs remain in the queue for manual intervention

## Settings

### Application Settings

Access application settings through the gear icon:
- Printer configuration
- Network settings
- Display preferences

### Network Settings

- HTTP server port (Windows only)
- Network timeout values
- Discovery timeout settings

## Best Practices

### For Optimal Performance

1. **Network Setup**:
   - Ensure all devices are on the same network
   - Use wired connections when possible for printers
   - Minimize network congestion during peak hours

2. **Printer Maintenance**:
   - Keep printers powered on and connected
   - Regularly check paper and ink levels
   - Perform routine maintenance as recommended by the manufacturer

3. **File Preparation**:
   - Use standard PDF formats for best compatibility
   - Keep image files at appropriate resolutions
   - Avoid extremely large files that may cause timeouts

### For Reliability

1. **Regular Monitoring**:
   - Check the print queue regularly for failed jobs
   - Monitor printer status and address issues promptly
   - Review error logs for recurring problems

2. **Backup Configuration**:
   - Keep a record of printer IP addresses and settings
   - Regularly export printer configurations
   - Have a plan for replacing failed printers

## Support

### Getting Help

If you encounter issues not covered in this guide:

1. Check the application logs for detailed error messages
2. Verify all network connections and device statuses
3. Consult the troubleshooting section above
4. Contact technical support with:
   - Error messages
   - Steps to reproduce the issue
   - Device and network information

### Reporting Issues

To report bugs or request features:
1. Open an issue on the project's GitHub repository
2. Provide detailed information about the problem
3. Include steps to reproduce the issue
4. Attach relevant screenshots or logs if possible

## Frequently Asked Questions

### Q: Can I print to printers on different networks?
A: The application is designed to work with printers on the same local network. For remote printing, you would need to set up VPN access or use cloud printing services.

### Q: What file formats are supported?
A: The application supports PDF files and common image formats (JPG, PNG). Other formats need to be converted to PDF first.

### Q: How many printers can I use simultaneously?
A: The application can work with as many printers as your network can support. Performance may be affected by network bandwidth and printer capabilities.

### Q: What happens if a printer is offline?
A: Print jobs sent to offline printers will fail and be automatically retried. The job will succeed for online printers, and only the failed printer will be retried.

### Q: Can I schedule print jobs for later?
A: The current version processes jobs immediately. Scheduled printing is planned for a future release.

### Q: Is my data secure?
A: Yes, the application follows security best practices. Printer configurations are stored securely, and no sensitive data is transmitted over the network without encryption.