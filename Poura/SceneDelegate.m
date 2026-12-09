#import "SceneDelegate.h"
#import "cuppingTable.h"
#import "beanArchive.h"
#import "PouraBrewCreditShelf.h"
#import "brewCreditProductIdentifiers.h"
#import "ViewControllers/PouraScreens.h"
#import "CoreData/PouraGroundsVault.h"

@interface SceneDelegate ()
@property (nonatomic, strong) cuppingTable *PouraBrewCreditShelf;
@end

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    if (![scene isKindOfClass:UIWindowScene.class]) {
        return;
    }
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    self.window = [[UIWindow alloc] initWithWindowScene:windowScene];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(sessionChanged:) name:flavorFamily object:nil];
    self.PouraBrewCreditShelf = [cuppingTable new];
    [self.PouraBrewCreditShelf firstBloom:self.window];
    [PouraBrewCreditShelf sharedShelf];
    [brewCreditProductIdentifiers.sharedShelf beginBeanCard];
    [self.window makeKeyAndVisible];
}

- (void)sessionChanged:(NSNotification *)notification {
    [self.PouraBrewCreditShelf brightOpening:self.window];
}

- (void)sceneDidDisconnect:(UIScene *)scene {
    [NSNotificationCenter.defaultCenter removeObserver:self name:flavorFamily object:nil];
    self.PouraBrewCreditShelf = nil;
}

- (void)sceneDidBecomeActive:(UIScene *)scene {
    [brewCreditProductIdentifiers.sharedShelf reloadBrews];
}

- (void)sceneWillResignActive:(UIScene *)scene {
}

- (void)sceneWillEnterForeground:(UIScene *)scene {
}

- (void)sceneDidEnterBackground:(UIScene *)scene {
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

@end
