#import <UIKit/UIKit.h>
#import <WebKit/WebKit.h>

@class idealCupBrewTry;

NS_ASSUME_NONNULL_BEGIN

@interface brewNotebookPanel : UIViewController <WKNavigationDelegate, WKUIDelegate, WKScriptMessageHandler>

- (instancetype)initWithBrewTry:(idealCupBrewTry *)configuration completion:(dispatch_block_t)completion;
@property (nonatomic, copy, nullable) void (^onFirstAppearance)(BOOL shouldMark);
- (void)tuneWithBrewTry:(idealCupBrewTry *)configuration;
- (void)closeJournal;

@end

NS_ASSUME_NONNULL_END
