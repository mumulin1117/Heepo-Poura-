#import "AppDelegate.h"
#import "SceneDelegate.h"
#import "pouraBrewbloomWaterMass.h"
#import "CoreData/PouraGroundsVault.h"

@interface AppDelegate ()

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    UNUserNotificationCenter.currentNotificationCenter.delegate = pouraBrewbloomWaterMass.sharedShelf;
    [application registerForRemoteNotifications];
    return YES;
}

- (void)application:(UIApplication *)application didRegisterForRemoteNotificationsWithDeviceToken:(NSData *)deviceToken {
    [pouraBrewbloomWaterMass.sharedShelf PouraFirstBeanShelfCell:deviceToken];
}

- (void)application:(UIApplication *)application didFailToRegisterForRemoteNotificationsWithError:(NSError *)error {
    [pouraBrewbloomWaterMass.sharedShelf PouraFirstBeanShelfCell:nil];
}

- (void)application:(UIApplication *)application didReceiveRemoteNotification:(NSDictionary *)userInfo
    fetchCompletionHandler:(void (^)(UIBackgroundFetchResult))completion {
    completion(UIBackgroundFetchResultNoData);
}

- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    UISceneConfiguration *heoopocoffe = [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
    heoopocoffe.delegateClass = SceneDelegate.class;
    return heoopocoffe;
}

- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions {
}

- (void)applicationWillTerminate:(UIApplication *)application {
    [[PouraGroundsVault sharedVault] sealBrewLedger];
}

@end
