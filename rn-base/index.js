import {AppRegistry} from 'react-native';
import {App} from './src/app/App';
import appConfig from './app.config';

AppRegistry.registerComponent(appConfig.name, () => App);
