import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:permission_handler/permission_handler.dart';
import '../data/models/bill_model.dart';
import '../data/models/user_model.dart';
import '../ui/shared/theme.dart';

class PrintService {
  static final BlueThermalPrinter _bluetooth = BlueThermalPrinter.instance;

  static Future<void> printBillReceipt(BuildContext context, BillModel bill, UserModel user) async {
    await [
      Permission.bluetooth,
      Permission.bluetoothConnect,
      Permission.bluetoothScan,
      Permission.location,
    ].request();

    bool? isConnected = await _bluetooth.isConnected;
    List<BluetoothDevice> devices = [];
    try {
      devices = await _bluetooth.getBondedDevices();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengambil daftar printer: $e')),
        );
      }
      return;
    }

    if (devices.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak ada printer bluetooth ter-pair.')),
        );
      }
      return;
    }

    if (isConnected == true) {
      // Langsung print jika sudah connect
      _printData(bill, user);
      return;
    }

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Pilih Printer'),
            content: SizedBox(
              width: double.maxFinite,
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: devices.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.print),
                    title: Text(devices[index].name ?? ''),
                    subtitle: Text(devices[index].address ?? ''),
                    onTap: () async {
                      Navigator.pop(context);
                      await _connectAndPrint(context, devices[index], bill, user);
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
            ],
          );
        },
      );
    }
  }

  static Future<void> _connectAndPrint(
      BuildContext context, BluetoothDevice device, BillModel bill, UserModel user) async {
    try {
      await _bluetooth.connect(device);
      _printData(bill, user);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal koneksi ke printer: $e'),
            backgroundColor: AppTheme.primary,
          ),
        );
      }
    }
  }

  static void _printData(BillModel bill, UserModel user) {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    _bluetooth.isConnected.then((isConnected) {
      if (isConnected == true) {
        _bluetooth.printCustom("WIFA DWIAULIA", 2, 1);
        _bluetooth.printNewLine();
        _bluetooth.printCustom("Struk Pembayaran Internet", 1, 1);
        _bluetooth.printCustom("--------------------------------", 1, 1);
        _bluetooth.printLeftRight("No. Tagihan", bill.id?.toString() ?? '-', 1);
        _bluetooth.printLeftRight("Tanggal", bill.paymentDate ?? '-', 1);
        _bluetooth.printLeftRight("Pelanggan", user.name, 1);
        _bluetooth.printLeftRight("Periode", bill.month, 1);
        _bluetooth.printLeftRight("Status", bill.status.toUpperCase(), 1);
        _bluetooth.printCustom("--------------------------------", 1, 1);
        _bluetooth.printLeftRight("TOTAL", formatCurrency.format(bill.amount), 1);
        _bluetooth.printCustom("--------------------------------", 1, 1);
        _bluetooth.printNewLine();
        _bluetooth.printCustom("Terima Kasih", 1, 1);
        _bluetooth.printCustom("Layanan Internet Terbaik Anda", 1, 1);
        _bluetooth.printNewLine();
        _bluetooth.printNewLine();
        _bluetooth.printNewLine();
        _bluetooth.paperCut();
        
        // Putus koneksi setelah selesai
        _bluetooth.disconnect();
      }
    });
  }
}
