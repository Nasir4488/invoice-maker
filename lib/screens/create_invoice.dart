import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:invoice_maker/models/invoice_data.dart';
import 'package:invoice_maker/models/invoice_template.dart';
import 'package:invoice_maker/themes/app_text_styles.dart';
import 'package:invoice_maker/screens/settings/createBusinessInvoice/businessInvoiceTemplate.dart';
import 'package:invoice_maker/widgets/taxInvoiceTemplate.dart';
import 'package:invoice_maker/widgets/serviceReceiptTemplate.dart';
import '../widgets/cashReceiptTemplate.dart';

class CreateInvoice extends StatefulWidget {
  const CreateInvoice({super.key});

  @override
  State<CreateInvoice> createState() => _CreateInvoiceState();
}

class _CreateInvoiceState extends State<CreateInvoice> {
  final List<InvoiceTemplate> templates = [
    InvoiceTemplate(
      id: 1,
      name: "Cash Receipt",
      description: "Simple payment receipt",
      color: Colors.blue,
      iconPath: "assets/icons/folder.png",
    ),
    InvoiceTemplate(
      id: 2,
      name: "Business Invoice",
      description: "Professional billing invoice",
      color: Colors.purple,
      iconPath: "assets/icons/folder.png",
    ),

    // InvoiceTemplate(
    //   id: 3,
    //   name: "Tax Invoice",
    //   description: "Tax compliant invoice",
    //   color: Colors.green,
    //   iconPath: "assets/icons/folder.png",
    // ),
    // InvoiceTemplate(
    //   id: 4,
    //   name: "Service Receipt",
    //   description: "Service payment receipt",
    //   color: Colors.orange,
    //   iconPath: "assets/icons/folder.png",
    // ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Color(0xFF2D3748), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Color(0xFF667EEA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.receipt_long, color: Colors.white, size: 20),
            ),
            SizedBox(width: 12),
            Text(
              "Invoice Home",
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: Color(0xFF2D3748),
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Color(0xFFFBBF24),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "Sign In",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  margin: EdgeInsets.only(bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Choose Template",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1A202C),
                          letterSpacing: -1,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "Select a professional template to create your invoice",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF718096),
                          fontWeight: FontWeight.w400,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                // Templates Grid
                GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.65,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: templates.length,
                  itemBuilder: (context, index) {
                    return _buildTemplateCard(templates[index]);
                  },
                ),

                SizedBox(height: 40),

                // Create Button
                Container(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      _showTemplateSelection();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF667EEA),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          size: 22,
                          color: Colors.white,
                        ),
                        SizedBox(width: 12),
                        Text(
                          "Create Invoice",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateCard(InvoiceTemplate template) {
    return GestureDetector(
      onTap: () {
        if(template.id==1){Get.to(CashReceiptTemplate(invoiceData: sampleData));}
        if (template.id == 2) {
          Get.to(() => BusinessInvoiceTemplate(invoiceData: sampleData,isInvoice: true,inVoiceType: "bussiness",));
        }

        if(template.id==3){Get.to(TaxInvoiceTemplate(invoiceData: sampleData));}
        if(template.id==4){Get.to(ServiceReceiptTemplate(invoiceData: sampleData));}
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: Offset(0, 8),
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 6,
              offset: Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Column(
            children: [
              // Template Preview Area
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        template.color.withOpacity(0.15),
                        template.color.withOpacity(0.05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Background Pattern
                      Positioned(
                        top: -20,
                        right: -20,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: template.color.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // Main Icon
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: template.color.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: template.color.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: Image.asset(
                                template.iconPath,
                                width: 32,
                                height: 32,
                                color: template.color,
                                errorBuilder: (context, error, stackTrace) {
                                  return Icon(
                                    Icons.description_outlined,
                                    size: 32,
                                    color: template.color,
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 12),
                            // Preview Badge
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: template.color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                "PREVIEW",
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: template.color,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Template Info
              Expanded(
                flex: 2,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        template.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF2D3748),
                          letterSpacing: -0.2,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 6),
                      Text(
                        template.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF718096),
                          fontWeight: FontWeight.w400,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTemplateSelection() {
    // You can add a bottom sheet or dialog for template selection
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Select a template above to get started'),
        backgroundColor: Color(0xFF667EEA),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}