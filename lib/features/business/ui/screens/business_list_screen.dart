import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme.dart';
import '../../data/models/business.dart';
import '../../providers/business_provider.dart';
import '../widgets/business_card.dart';


class BusinessListScreen extends StatelessWidget {
  const BusinessListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Businesses', style: CustomTheme.headline1.copyWith(color: Colors.white)),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: TextField(
                decoration: InputDecoration(
                  labelText: 'Search',
                  labelStyle: CustomTheme.bodyText2,
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: CustomTheme.primaryColor),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  prefixIcon: Icon(Icons.search, color: CustomTheme.primaryColor),
                ),
                onChanged: (value) => context.read<BusinessProvider>().searchBusinesses(value),
              ),
            ),
            Expanded(
              child: Consumer<BusinessProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return Center(
                      child: CircularProgressIndicator(color: CustomTheme.primaryColor),
                    );
                  }
                  if (provider.error != null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Error: ${provider.error}',
                            style: CustomTheme.bodyText1.copyWith(color: CustomTheme.errorColor),
                          ),
                          SizedBox(height: 8.h),
                          ElevatedButton(
                            onPressed: provider.fetchBusinesses,
                            child: Text('Retry', style: CustomTheme.buttonText),
                          ),
                        ],
                      ),
                    );
                  }
                  if (provider.businesses.isEmpty) {
                    return Center(
                      child: Text('No businesses found', style: CustomTheme.bodyText1),
                    );
                  }
                  return ListView.builder(
                    itemCount: provider.businesses.length,
                    itemBuilder: (context, index) {
                      final business = provider.businesses[index];
                      return BusinessCard<Business>(
                        item: business,
                        getName: (b) => b.name,
                        getLocation: (b) => b.location,
                        getContact: (b) => b.contactNumber,
                        onTap: () => Navigator.pushNamed(
                          context,
                          '/details',
                          arguments: business,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
