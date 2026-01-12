import 'package:flutter/material.dart';
import 'package:flyert/core/constants/fk_color.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/custom_navigation_bar.dart';
import 'package:flyert/core/shared/widgets/base/base_vm.dart';
import 'package:flyert/core/shared/widgets/custom_widgets/network_loading_view.dart';
import 'package:flyert/core/wrappers/toast_wrapper.dart';
import 'package:flyert/pages/detail/thread_article/vm/info_report_vm.dart';
import 'package:provider/provider.dart';

export 'package:flyert/pages/detail/thread_article/vm/info_report_vm.dart';

class FKInfoReportPage extends StatefulWidget {
  final FKReportType type;
  final int? tid;
  final int? fid;
  final int? pid; // rid in API
  final int? uid;
  final int? aid;
  final int? threadSpecial;

  const FKInfoReportPage({
    super.key,
    required this.type,
    this.fid,
    this.tid,
    this.pid,
    this.uid,
    this.aid,
    this.threadSpecial,
  });

  @override
  State<FKInfoReportPage> createState() => _FKInfoReportPageState();
}

class _FKInfoReportPageState extends State<FKInfoReportPage> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FKInfoReportVM(
        type: widget.type,
        fid: widget.fid,
        tid: widget.tid,
        pid: widget.pid,
        uid: widget.uid,
        aid: widget.aid,
        threadSpecial: widget.threadSpecial,
      )..fetchReportReasons(),
      child: Builder(builder: (ctx) {
        return Scaffold(
          appBar: FKNavigationBar(
            title: const Text('举报原因'),
            rightAction: (_) async {
              if (!ctx.mounted) return;
              FKToast.showLoadingToast(ctx);
              final vm = ctx.read<FKInfoReportVM>();
              await vm.submitReport();
              if (ctx.mounted) {
                FKToast.showTextToast('举报成功', context: ctx);
                Navigator.of(ctx).pop();
              }
            },
            rightlist: const ['提交'],
            showNavBack: true,
          ),
          body: _buildBody(),
          backgroundColor: const Color(0xfff2f2f2),
        );
      }),
    );
  }

  Widget _buildBody() {
    return Selector<
        FKInfoReportVM,
        ({
          FKNetWorkingStatus status,
          int selectedIndex,
        })>(
      selector: (_, vm) => (
        status: vm.status,
        selectedIndex: vm.selectedIndex,
      ),
      builder: (context, data, child) {
        final status = data.status;
        if (status != FKNetWorkingStatus.successValid) {
          return FKNetworkingLoadingView(status, onErrorPressed: () {
            context.read<FKInfoReportVM>().fetchReportReasons();
          });
        }
        final dataList = context.read<FKInfoReportVM>().reportReasons;
        return ListView.separated(
          itemCount: dataList.length,
          separatorBuilder: (ctx, index) =>
              const Divider(height: 0.5, color: Color(0xe4e4e4e4), indent: 15),
          itemBuilder: (ctx, index) {
            return _buildItem(ctx, dataList, index);
          },
        );
      },
    );
  }

  Widget _buildItem(BuildContext ctx, List<String> list, int index) {
    final vm = ctx.read<FKInfoReportVM>();
    final isSelected = index == vm.selectedIndex;

    return GestureDetector(
      onTap: () {
        if (isSelected) {
          vm.setSelectedIndex(-1);
        } else {
          vm.setSelectedIndex(index);
        }
      },
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? FKColor.blueColor : FKColor.grayColor,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                vm.reportReasons[index],
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xff666666),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
