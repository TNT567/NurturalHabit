// common/UserManager.ets
import { User } from './bean/User';
import preferences from '@ohos.data.preferences';
import { BusinessError } from '@ohos.base';
import common from '@ohos.app.ability.common';

// 定义用户对象接口，用于JSON解析
interface UserData {
  id?: number;
  username?: string;
  description?: string;
  email?: string;
  phone?: string;
  avatar?: string;
  token?: string;
  isRemember?: boolean;
  lastLoginTime?: number;
}

export class UserManager {
  private static instance: UserManager;
  private preferences: preferences.Preferences | null = null;
  private currentUser: User | null = null;
  private appContext: common.Context | null = null; // 直接存储在类属性中
  private readonly PREFERENCES_NAME = 'user_preferences';
  private readonly USER_KEY = 'current_user';
  private readonly REMEMBER_KEY = 'remember_login';
  private readonly TOKEN_KEY = 'user_token';

  public static getInstance(): UserManager {
    if (!UserManager.instance) {
      UserManager.instance = new UserManager();
    }
    return UserManager.instance;
  }

  private constructor() {}

  // 设置上下文（从UIAbility传递）
  setContext(context: common.Context): void {
    this.appContext = context;
  }

  // 初始化Preferences
  async init(): Promise<void> {
    try {
      if (!this.appContext) {
        console.error('Context not set for UserManager');
        return;
      }
      this.preferences = await preferences.getPreferences(this.appContext, this.PREFERENCES_NAME);
      console.info('UserManager initialized');
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      console.error('Failed to init UserManager:', JSON.stringify(err));
    }
  }

  // 用户登录
  async login(username: string, password: string, remember: boolean = false): Promise<User | null> {
    try {
      // 模拟登录验证
      if (!username || !password) {
        throw new Error('用户名和密码不能为空');
      }

      // 模拟网络请求，这里可以替换为实际的API调用
      await this.simulateLoginRequest(username, password);

      // 创建用户对象
      const user: User = new User(username);
      user.id = Math.floor(Math.random() * 10000);
      user.email = `${username}@example.com`;
      user.phone = '13800138000';
      user.avatar = this.getRandomAvatar();
      user.token = this.generateToken();
      user.isRemember = remember;
      user.lastLoginTime = new Date().getTime();

      // 保存用户信息
      this.currentUser = user;
      await this.saveUser(user);

      console.info('User logged in:', user.username);
      return user;

    } catch (error) {
      const err: Error = error as Error;
      console.error('Login failed:', err.message);
      return null;
    }
  }

  // 用户注册
  async register(username: string, password: string, email: string, phone: string): Promise<boolean> {
    try {
      // 验证输入
      if (!username || !password || !email) {
        throw new Error('请填写完整信息');
      }

      if (password.length < 6) {
        throw new Error('密码长度至少6位');
      }

      // 模拟网络请求
      await this.simulateRegisterRequest(username, password, email, phone);

      console.info('User registered:', username);
      return true;

    } catch (error) {
      const err: Error = error as Error;
      console.error('Register failed:', err.message);
      return false;
    }
  }

  // 获取当前用户
  getCurrentUser(): User | null {
    return this.currentUser;
  }

  // 检查是否已登录
  isLoggedIn(): boolean {
    return this.currentUser !== null && this.currentUser.token !== '';
  }

  // 用户登出
  async logout(): Promise<void> {
    try {
      this.currentUser = null;

      if (this.preferences) {
        // 只清除token，保留记住的用户名
        await this.preferences.delete(this.TOKEN_KEY);
        await this.preferences.flush();
      }

      console.info('User logged out');
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      console.error('Logout failed:', JSON.stringify(err));
    }
  }

  // 保存用户信息
  private async saveUser(user: User): Promise<void> {
    try {
      if (this.preferences) {
        // 保存用户信息到Preferences
        const userData: string = JSON.stringify(user);
        await this.preferences.put(this.USER_KEY, userData);

        if (user.isRemember) {
          await this.preferences.put(this.REMEMBER_KEY, true);
          await this.preferences.put(this.TOKEN_KEY, user.token);
        } else {
          await this.preferences.delete(this.REMEMBER_KEY);
          await this.preferences.delete(this.TOKEN_KEY);
        }

        await this.preferences.flush();
        console.info('User data saved');
      }
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      console.error('Failed to save user:', JSON.stringify(err));
    }
  }

  // 加载保存的用户信息
  async loadSavedUser(): Promise<User | null> {
    try {
      // 确保有上下文
      if (!this.appContext) {
        console.warn('Cannot load saved user: context not set');
        return null;
      }

      // 初始化preferences（如果还没有）
      if (!this.preferences) {
        await this.init();
      }

      if (this.preferences) {
        const hasRemember: boolean = await this.preferences.get(this.REMEMBER_KEY, false) as boolean;

        if (hasRemember) {
          const userData: string = await this.preferences.get(this.USER_KEY, '') as string;
          if (userData && userData !== '') {
            const userObj: UserData = JSON.parse(userData) as UserData;
            const user = new User(
              userObj.username || '',
              userObj.description || ''
            );

            // 复制其他属性
            user.id = userObj.id || 0;
            user.email = userObj.email || '';
            user.phone = userObj.phone || '';
            user.avatar = userObj.avatar || '👤';
            user.token = userObj.token || '';
            user.isRemember = userObj.isRemember || false;
            user.lastLoginTime = userObj.lastLoginTime || 0;

            // 验证token是否有效
            const savedToken: string = await this.preferences.get(this.TOKEN_KEY, '') as string;
            if (savedToken === user.token) {
              this.currentUser = user;
              console.info('Loaded saved user:', user.username);
              return user;
            }
          }
        }
      }

      return null;
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      console.error('Failed to load saved user:', JSON.stringify(err));
      return null;
    }
  }

  // 更新用户信息
  async updateUserInfo(user: User): Promise<boolean> {
    try {
      if (this.preferences && this.currentUser && this.currentUser.id === user.id) {
        this.currentUser = user;
        await this.saveUser(user);
        console.info('User info updated');
        return true;
      }
      return false;
    } catch (error) {
      const err: BusinessError = error as BusinessError;
      console.error('Failed to update user info:', JSON.stringify(err));
      return false;
    }
  }

  // 模拟登录请求
  private async simulateLoginRequest(username: string, password: string): Promise<void> {
    return new Promise<void>((resolve: () => void, reject: (reason: Error) => void) => {
      setTimeout(() => {
        // 模拟验证逻辑
        if (username === 'demo' && password === '123456') {
          resolve();
        } else if (username && password) {
          // 对于其他用户也允许登录（演示用）
          resolve();
        } else {
          reject(new Error('用户名或密码错误'));
        }
      }, 500);
    });
  }

  // 模拟注册请求
  private async simulateRegisterRequest(username: string, password: string, email: string, phone: string): Promise<void> {
    return new Promise<void>((resolve: () => void) => {
      setTimeout(() => {
        // 模拟注册成功
        resolve();
      }, 500);
    });
  }

  // 生成随机token
  private generateToken(): string {
    const randomPart1: string = Math.random().toString(36).substring(2);
    const randomPart2: string = Math.random().toString(36).substring(2);
    return randomPart1 + randomPart2;
  }

  // 获取随机头像
  private getRandomAvatar(): string {
    const avatars: string[] = [
      '👨', '👩', '👨‍💼', '👩‍💼', '👨‍🎓', '👩‍🎓',
      '👨‍🚀', '👩‍🚀', '👨‍⚕️', '👩‍⚕️', '👨‍🍳', '👩‍🍳'
    ];
    const randomIndex: number = Math.floor(Math.random() * avatars.length);
    return avatars[randomIndex];
  }
}
