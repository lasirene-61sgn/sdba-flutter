import 'package:flutter/material.dart';
import 'package:flutter_app/screens/commitie/model/commitie_model.dart';
import 'package:flutter_app/screens/commitie/notifier/commitie_notifier.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../config/theme.dart';

class CommitteeScreen extends ConsumerStatefulWidget {
  const CommitteeScreen({super.key});

  @override
  ConsumerState<CommitteeScreen> createState() => _CommitteeScreenState();
}

class _CommitteeScreenState extends ConsumerState<CommitteeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(committeeNotifierProvider.notifier).loadCommittee();
    });
  }

  @override
  Widget build(BuildContext context) {
    final committeeState = ref.watch(committeeNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Committee Members'),
      ),
      body: SafeArea(
        child: committeeState.isLoading && committeeState.committeeMap.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : committeeState.committeeMap.isEmpty
            ? const Center(child: Text('No committee members found'))
            : ListView.builder(
                padding: EdgeInsets.all(16.r),
                itemCount: committeeState.committeeMap.keys.length,
                itemBuilder: (context, index) {
                  final groupName = committeeState.committeeMap.keys.elementAt(
                    index,
                  );
                  final members = committeeState.committeeMap[groupName]!;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: 12.h, top: 8.h),
                        child: Text(
                          groupName,
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 14.h,
                              crossAxisSpacing: 16.w,
                              mainAxisExtent: 250.h,
                            ),
                        itemCount: members.length,
                        itemBuilder: (context, memberIndex) {
                          return _buildCommitteeMemberCard(
                            members[memberIndex],
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),
      ),
    );
  }

  Widget _buildCommitteeMemberCard(CommitteeMember member) {
    return InkWell(
      onTap: () {
        if (member.phone.isEmpty) return;
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Contact ${member.postName}'),
            content: Text('Do you want to call ${member.name}?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  Navigator.pop(context);
                  final Uri callUri = Uri(scheme: 'tel', path: member.phone);
                  if (await canLaunchUrl(callUri)) {
                    await launchUrl(callUri);
                  }
                },
                icon: Icon(Icons.call, size: 16.sp),
                label: const Text('Call Now'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
      borderRadius: BorderRadius.circular(8.r),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.backgroundWhite,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppTheme.dividerGrey, width: 1.w),
        ),
        child: Column(
          children: [
            SizedBox(height: 16.h),

            // Avatar
            Container(
              width: 80.w,
              height: 80.h,
              decoration: BoxDecoration(
                color: AppTheme.backgroundGrey,
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primaryBlue, width: 2.w),
              ),
              child: member.imagePath != null
                  ? ClipOval(
                      child: Image.network(
                        member.imagePath!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.person,
                          color: AppTheme.primaryBlue,
                          size: 50.sp,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.person,
                      color: AppTheme.primaryBlue,
                      size: 50.sp,
                    ),
            ),

            SizedBox(height: 10.h),

            // FLEXIBLE CONTENT
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Name
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Text(
                      member.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  SizedBox(height: 6.h),

                  // Mobile
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.phone,
                          size: 14.sp,
                          color: AppTheme.textGrey,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            member.phone,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppTheme.textGrey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Divider
            Container(
              height: 1.h,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              color: AppTheme.dividerGrey,
            ),

            SizedBox(height: 8.h),

            // Position
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                member.postName,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.backgroundWhite,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: 12.h),
          ],
        ),
      ),
    );
  }
}
