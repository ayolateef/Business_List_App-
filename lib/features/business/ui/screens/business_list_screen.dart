import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme.dart';
import '../../providers/business_provider.dart';
import '../widgets/animated_button.dart';
import '../widgets/business_card.dart';
import 'package:shimmer/shimmer.dart';

class BusinessListScreen extends StatelessWidget {
  const BusinessListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomTheme.backgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: CustomTheme.backgroundGradient,
        ),
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              AppBar(
                title: Text('Businesses', style: CustomTheme.headline1.copyWith(color: Colors.white)),
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: CustomTheme.buttonGradient,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(16.w),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8.r,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Search Businesses',
                      labelStyle: CustomTheme.bodyText2,
                      prefixIcon: Icon(Icons.search, color: CustomTheme.primaryColor),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                    ),
                    onChanged: (value) => context.read<BusinessProvider>().search(value),
                  ),
                ),
              ),
              Expanded(
                child: Consumer<BusinessProvider>(
                  builder: (context, provider, child) {
                    if (provider.isLoading || provider.isSearching) {
                      return Shimmer.fromColors(
                        baseColor: Colors.grey[300]!,
                        highlightColor: Colors.grey[100]!,
                        child: ListView.builder(
                          itemCount: 5,
                          itemBuilder: (context, index) {
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                              child: Container(
                                height: 80.h,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }
                    if (provider.error != null) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, color: CustomTheme.errorColor, size: 48.sp),
                            SizedBox(height: 8.h),
                            Text(
                              'Error: ${provider.error}',
                              style: CustomTheme.bodyText1.copyWith(color: CustomTheme.errorColor),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 16.h),
                            ScaleTransitionButton(
                              onPressed: provider.fetchBusinesses,
                              child: Text('Retry', style: CustomTheme.buttonText),
                            ),
                          ],
                        ),
                      );
                    }
                    if (provider.searchQuery.isNotEmpty && provider.businesses.isEmpty) {
                      return Center(
                        child: Text('No search results found', style: CustomTheme.bodyText1),
                      );
                    }
                    if (provider.businesses.isEmpty) {
                      return Center(
                        child: Text('No businesses found', style: CustomTheme.bodyText1),
                      );
                    }
                    return ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                      itemCount: provider.businesses.length,
                      itemBuilder: (context, index) {
                        final business = provider.businesses[index];
                        return AnimatedBusinessCard(
                          item: business,
                          getName: (b) => b.name,
                          getLocation: (b) => b.locations.join(', '),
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
      ),
    );
  }
}

