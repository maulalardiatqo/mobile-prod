import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../attainment/controllers/attainment_pdf_api.dart';
import '../controllers/entertain_controller.dart';

import 'entertain_pdf_view.dart';
import 'image_preview_view.dart';

class AttachmentListView extends GetView<EntertainController> {
  // const SystemNotesView({Key? key}) : super(key: key);
  final String transID;
  const AttachmentListView({Key? key, required this.transID}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final entertainController = Get.find<EntertainController>();
    entertainController.getAttachment(transID);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attachment'),
        backgroundColor: const Color.fromRGBO(12, 23, 79, 1),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Obx(() {
        if (entertainController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        } else if (entertainController.attachmentList.isEmpty) {
          return const Center(child: Text('No attachments available.'));
        } else {
          return ListView.builder(
            itemCount: entertainController.attachmentList.length,
            itemBuilder: (context, index) {
              final attachment = entertainController.attachmentList[index];
              final jenisFile = attachment['jenis_file'];

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    attachment['keterangan'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    jenisFile == 'dokumen' ? 'Document' : 'Image',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  onTap: () {
                    if (jenisFile == 'dokumen') {
                      openPDFFromUrl(context, attachment['file_url']);
                    } else {
                      Get.to(
                          () => ImagePreviewPage(url: attachment['file_url']),
                          transition: Transition.rightToLeft);
                    }
                  },
                ),
              );
            },
          );
        }
      }),
    );
  }
}

Future<void> openPDFFromUrl(BuildContext context, String url) async {
  final file = await PDFApi.loadNetwork(url);
  openPDF(context, file);
}

Future<void> openPDF(BuildContext context, File pdfFile) async {
  await Navigator.push(
    context,
    MaterialPageRoute(
        builder: (context) => PDFViewerPageEntertain(file: pdfFile)),
  );
}
