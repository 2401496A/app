import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:SusTrack/services/nets_service.dart';
import 'package:SusTrack/widgets/nets_fail.dart';
import 'package:SusTrack/widgets/nets_success.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart';

class NETSQR extends StatefulWidget {
  Function register;
  NETSQR(this.register);

  @override
  State<NETSQR> createState() => _NETSQRState();
}

class _NETSQRState extends State<NETSQR> {
  NETSService netsService = GetIt.instance<NETSService>();

  Uint8List? qrCode;
  String? txnRetrievalRef;
  String? responseCode;
  String? message;

  int? timeLeft = 300;
  String formattedTime = '';

  late Timer _timer;

  @override
  void initState() {
    super.initState();
    getQrCode();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timeLeft! > 0) {
        if (!mounted) return; 
        setState(() {
          timeLeft = timeLeft! - 1;
          formattedTime =
              '${(timeLeft! ~/ 60).toString().padLeft(2, '0')}:${(timeLeft! % 60).toString().padLeft(2, '0')}';
        });
      } else {
        timer.cancel();
        netsService.cancelWebhook();
        if (txnRetrievalRef != null) {
          queryAPI(txnRetrievalRef!);
        }
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    netsService.cancelWebhook();
    super.dispose();
  }

  void getQrCode() async {
    Response requestResponse = await netsService.requestAPI();
    var data = requestResponse.body;
    var decodedData = jsonDecode(data);
    if (!mounted) return; 
    setState(() {
      qrCode = base64Decode(decodedData['result']['data']['qr_code']);
    });
    txnRetrievalRef = decodedData['result']['data']['txn_retrieval_ref'];

    getWebHookAPI(txnRetrievalRef);
  }

  void getWebHookAPI(txnRetrievalRef) async {
    print('txnRetrievalRef: $txnRetrievalRef');

    Response requestResponse = await netsService.webhookAPI(txnRetrievalRef);
    final responseBody = requestResponse.body;

    if (responseBody.contains('data:')) {
      String jsonData = responseBody.split('data:')[1];
      var decodedData = jsonDecode(jsonData);

      if (!mounted) return; 
      setState(() {
        message = decodedData['message'];
        responseCode = decodedData['response_code'];
      });
    }
  }

  void queryAPI(String txnRetrievalRef) async {
    Response requestResponse = await netsService.queryAPI(txnRetrievalRef);
    var data = requestResponse.body;
    var decodedData = jsonDecode(data);
    if (!mounted) return; 
    setState(() {
      responseCode = decodedData['result']['data']['response_code'];
    });
  }

  Widget displayQRCode() {
    return Column(
      children: [
        Image.memory(qrCode!),
        responseCode == '00'
            ? Center()
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  formattedTime,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
        Image.asset(
          'images/netsQrInfo.png',
          width: MediaQuery.of(context).size.width * 0.8,
        ),
        SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        qrCode != null &&
                timeLeft! > 0 &&
                responseCode == null &&
                message == null
            ? displayQRCode()
            : message == 'QR code scanned' && responseCode == '00'
                ? NETSSuccess()
                : responseCode != null
                    ? NETSFail()
                    : message == "Timeout"
                        ? displayQRCode()
                        : Center(),
        ElevatedButton(
          onPressed: message == 'QR code scanned' && responseCode == '00'
              ? () {
                  widget.register(context);
                }
              : null,
          child: const Text('Register'),
        ),
      ],
    );
  }
}
