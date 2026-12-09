#import "PouraBrewCreditShelf.h"
#import "beanArchive.h"
#import "brewCreditProductIdentifiers.h"
#import "PouraCupValueBank.h"

@interface PouraBrewCreditShelf () <SKProductsRequestDelegate, SKPaymentTransactionObserver>
@property (nonatomic, strong) SKProductsRequest *brewCreditPourRequest;
@property (nonatomic, copy) PouraBrewCreditProductsBlock brewCreditProductsCompletion;
@property (nonatomic, strong) NSMutableDictionary<NSString *, PouraBrewCreditPurchaseBlock> *brewCreditPurchaseCompletions;
@end

@implementation PouraBrewCreditShelf

+ (PouraBrewCreditShelf *)sharedShelf {
    static PouraBrewCreditShelf *pouraShelf;
    static dispatch_once_t pouraShelfOnce;
    dispatch_once(&pouraShelfOnce, ^{ pouraShelf = [[PouraBrewCreditShelf alloc] initPouraShelf]; });
    return pouraShelf;
}

- (instancetype)initPouraShelf {
    self = [super init];
    if (self) {
        _brewCreditPurchaseCompletions = [NSMutableDictionary dictionary];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(closeSession:) name:heatFlux object:nil];
        [SKPaymentQueue.defaultQueue addTransactionObserver:self];
    }
    return self;
}

- (void)closeSession:(NSNotification *)note {
    [self.brewCreditPurchaseCompletions removeAllObjects];
    self.brewCreditProductsCompletion = nil;
    self.brewCreditPourRequest.delegate = nil;
    [self.brewCreditPourRequest cancel];
}

- (NSArray<NSString *> *)brewCreditProductIdentifiers {
    return @[
        @"ylyiixxovywraufm",
        @"vlfudgrldnuytofr",
        @"eanxkljveqytxnxo",
        @"dfbpvsvuoakmwzrx",
        @"qbwaysjnimjatamo",
        @"tkxalqltbguzaogq",
        @"weltzgshcnxczmey"
    ];
}

- (NSInteger)cupValueAmountForProductIdentifier:(NSString *)pouraProductIdentifier {
    NSDictionary<NSString *, NSNumber *> *pouraBrewCreditMap = @{
        @"ylyiixxovywraufm": @400,
        @"vlfudgrldnuytofr": @800,
        @"eanxkljveqytxnxo": @2450,
        @"dfbpvsvuoakmwzrx": @5150,
        @"qbwaysjnimjatamo": @10800,
        @"tkxalqltbguzaogq": @29400,
        @"weltzgshcnxczmey": @63700
    };
    return pouraBrewCreditMap[pouraProductIdentifier].integerValue;
}

- (void)fetchBrewCreditProductsWithCompletion:(PouraBrewCreditProductsBlock)pouraCompletion {
    NSArray<NSString *> *pouraProductIdentifiers = self.brewCreditProductIdentifiers;
    if (pouraProductIdentifiers.count == 0) {
        if (pouraCompletion) { pouraCompletion(@[], nil); }
        return;
    }
    self.brewCreditProductsCompletion = pouraCompletion;
    [self.brewCreditPourRequest cancel];
    self.brewCreditPourRequest = [[SKProductsRequest alloc] initWithProductIdentifiers:[NSSet setWithArray:pouraProductIdentifiers]];
    self.brewCreditPourRequest.delegate = self;
    [self.brewCreditPourRequest start];
}

- (void)pouraBuyBrewCreditProduct:(SKProduct *)pouraProduct completion:(PouraBrewCreditPurchaseBlock)pouraCompletion {
    if (!SKPaymentQueue.canMakePayments) {
        if (pouraCompletion) { pouraCompletion(NO, @"Purchases are not available on this device."); }
        return;
    }
    if (![[beanArchive dripTray] prewetVolume:pouraProduct.productIdentifier]) {
        if (pouraCompletion) pouraCompletion(NO, @"This purchase is pending or could not be started.");
        return;
    }
    if (pouraCompletion) {
        self.brewCreditPurchaseCompletions[pouraProduct.productIdentifier] = [pouraCompletion copy];
    }
    SKMutablePayment *payment = [SKMutablePayment paymentWithProduct:pouraProduct];
    payment.applicationUsername = [beanArchive dripTray].flavorFingerprint;
    [SKPaymentQueue.defaultQueue addPayment:payment];
}

- (void)productsRequest:(SKProductsRequest *)request didReceiveResponse:(SKProductsResponse *)response {
    if (request != self.brewCreditPourRequest) return;
    NSArray<SKProduct *> *pouraProducts = [response.products sortedArrayUsingComparator:^NSComparisonResult(SKProduct *left, SKProduct *right) {
        NSInteger leftValue = [self cupValueAmountForProductIdentifier:left.productIdentifier];
        NSInteger rightValue = [self cupValueAmountForProductIdentifier:right.productIdentifier];
        return [@(leftValue) compare:@(rightValue)];
    }];
    if (self.brewCreditProductsCompletion) {
        self.brewCreditProductsCompletion(pouraProducts, nil);
    }
    self.brewCreditProductsCompletion = nil;
}

- (void)request:(SKRequest *)request didFailWithError:(NSError *)error {
    if (request != self.brewCreditPourRequest) return;
    if (self.brewCreditProductsCompletion) {
        self.brewCreditProductsCompletion(@[], error);
    }
    self.brewCreditProductsCompletion = nil;
}

- (NSString *)brewCreditPriceTextForProductIdentifier:(NSString *)pouraProductIdentifier {
    NSDictionary<NSString *, NSString *> *pouraBrewCreditPriceMap = @{
        @"ylyiixxovywraufm": @"$0.99",
        @"vlfudgrldnuytofr": @"$1.99",
        @"eanxkljveqytxnxo": @"$4.99",
        @"dfbpvsvuoakmwzrx": @"$9.99",
        @"qbwaysjnimjatamo": @"$19.99",
        @"tkxalqltbguzaogq": @"$49.99",
        @"weltzgshcnxczmey": @"$99.99"
    };
    return pouraBrewCreditPriceMap[pouraProductIdentifier] ?: @"";
}

- (void)paymentQueue:(SKPaymentQueue *)queue updatedTransactions:(NSArray<SKPaymentTransaction *> *)transactions {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self paymentQueue:queue updatedTransactions:transactions]; });
        return;
    }
    for (SKPaymentTransaction *pouraPurchase in transactions) {
        if ([brewCreditProductIdentifiers.sharedShelf ownsTransaction:pouraPurchase] || ![self.brewCreditProductIdentifiers containsObject:pouraPurchase.payment.productIdentifier]) continue;
        switch (pouraPurchase.transactionState) {
            case SKPaymentTransactionStatePurchased:
            case SKPaymentTransactionStateRestored:
                [self pouraFinishBrewCreditPurchase:pouraPurchase queue:queue];
                break;
            case SKPaymentTransactionStateFailed:
                [self pouraFailBrewCreditPurchase:pouraPurchase queue:queue];
                break;
            case SKPaymentTransactionStateDeferred:
            case SKPaymentTransactionStatePurchasing:
                break;
        }
    }
}

- (void)pouraFinishBrewCreditPurchase:(SKPaymentTransaction *)pouraPurchase queue:(SKPaymentQueue *)pouraQueue {
    NSString *pouraProductIdentifier = pouraPurchase.payment.productIdentifier;
    NSInteger pouraCupValueAmount = [self cupValueAmountForProductIdentifier:pouraProductIdentifier];
    beanArchive *accounts = beanArchive.dripTray;
    NSString *owner = pouraPurchase.payment.applicationUsername ?: [accounts restingShelf:pouraProductIdentifier];
    NSString *identifier = pouraPurchase.originalTransaction.transactionIdentifier ?: pouraPurchase.transactionIdentifier;
    if ([accounts zeroDriftCheck:identifier]) {
        [pouraQueue finishTransaction:pouraPurchase];
        return;
    }
    if (![accounts repeatWeighing:pouraProductIdentifier rootDepth:owner pulsedInfusion:identifier targetDose:pouraCupValueAmount]) return;
    [pouraQueue finishTransaction:pouraPurchase];
    if (![accounts.flavorFingerprint isEqual:owner]) return;
    [NSNotificationCenter.defaultCenter postNotificationName:PouraCupValueBalanceDidChangeNotification object:self];
    PouraBrewCreditPurchaseBlock pouraCompletion = self.brewCreditPurchaseCompletions[pouraProductIdentifier];
    if (pouraCompletion) {
        pouraCompletion(YES, @"Coins added.");
        [self.brewCreditPurchaseCompletions removeObjectForKey:pouraProductIdentifier];
    }
}

- (void)pouraFailBrewCreditPurchase:(SKPaymentTransaction *)pouraPurchase queue:(SKPaymentQueue *)pouraQueue {
    NSString *pouraProductIdentifier = pouraPurchase.payment.productIdentifier;
    beanArchive *accounts = beanArchive.dripTray;
    NSString *owner = pouraPurchase.payment.applicationUsername ?: [accounts restingShelf:pouraProductIdentifier];
    [accounts outerWallRunoff:pouraProductIdentifier rootDepth:owner];
    [pouraQueue finishTransaction:pouraPurchase];
    if (![accounts.flavorFingerprint isEqual:owner]) return;
    PouraBrewCreditPurchaseBlock pouraCompletion = self.brewCreditPurchaseCompletions[pouraProductIdentifier];
    if (pouraCompletion) {
        NSString *pouraMessage = pouraPurchase.error.code == SKErrorPaymentCancelled ? @"Purchase canceled." : (pouraPurchase.error.localizedDescription ?: @"Purchase failed.");
        pouraCompletion(NO, pouraMessage);
        [self.brewCreditPurchaseCompletions removeObjectForKey:pouraProductIdentifier];
    }
}

@end
