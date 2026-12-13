import { colorIcon as Nf, SittingDog as Cf } from "../art.js";
var xo = { exports: {} }, kl = {}, ko = { exports: {} }, we = {};
/**
 * @license React
 * react.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var ic;
function Ef() {
  if (ic) return we;
  ic = 1;
  var o = Symbol.for("react.element"), c = Symbol.for("react.portal"), u = Symbol.for("react.fragment"), x = Symbol.for("react.strict_mode"), S = Symbol.for("react.profiler"), w = Symbol.for("react.provider"), T = Symbol.for("react.context"), H = Symbol.for("react.forward_ref"), A = Symbol.for("react.suspense"), I = Symbol.for("react.memo"), V = Symbol.for("react.lazy"), ee = Symbol.iterator;
  function oe(d) {
    return d === null || typeof d != "object" ? null : (d = ee && d[ee] || d["@@iterator"], typeof d == "function" ? d : null);
  }
  var B = { isMounted: function() {
    return !1;
  }, enqueueForceUpdate: function() {
  }, enqueueReplaceState: function() {
  }, enqueueSetState: function() {
  } }, R = Object.assign, Q = {};
  function Y(d, h, y) {
    this.props = d, this.context = h, this.refs = Q, this.updater = y || B;
  }
  Y.prototype.isReactComponent = {}, Y.prototype.setState = function(d, h) {
    if (typeof d != "object" && typeof d != "function" && d != null) throw Error("setState(...): takes an object of state variables to update or a function which returns an object of state variables.");
    this.updater.enqueueSetState(this, d, h, "setState");
  }, Y.prototype.forceUpdate = function(d) {
    this.updater.enqueueForceUpdate(this, d, "forceUpdate");
  };
  function Ne() {
  }
  Ne.prototype = Y.prototype;
  function me(d, h, y) {
    this.props = d, this.context = h, this.refs = Q, this.updater = y || B;
  }
  var Me = me.prototype = new Ne();
  Me.constructor = me, R(Me, Y.prototype), Me.isPureReactComponent = !0;
  var ne = Array.isArray, G = Object.prototype.hasOwnProperty, ge = { current: null }, U = { key: !0, ref: !0, __self: !0, __source: !0 };
  function C(d, h, y) {
    var j, N = {}, F = null, b = null;
    if (h != null) for (j in h.ref !== void 0 && (b = h.ref), h.key !== void 0 && (F = "" + h.key), h) G.call(h, j) && !U.hasOwnProperty(j) && (N[j] = h[j]);
    var le = arguments.length - 2;
    if (le === 1) N.children = y;
    else if (1 < le) {
      for (var te = Array(le), re = 0; re < le; re++) te[re] = arguments[re + 2];
      N.children = te;
    }
    if (d && d.defaultProps) for (j in le = d.defaultProps, le) N[j] === void 0 && (N[j] = le[j]);
    return { $$typeof: o, type: d, key: F, ref: b, props: N, _owner: ge.current };
  }
  function ue(d, h) {
    return { $$typeof: o, type: d.type, key: h, ref: d.ref, props: d.props, _owner: d._owner };
  }
  function J(d) {
    return typeof d == "object" && d !== null && d.$$typeof === o;
  }
  function pe(d) {
    var h = { "=": "=0", ":": "=2" };
    return "$" + d.replace(/[=:]/g, function(y) {
      return h[y];
    });
  }
  var Ce = /\/+/g;
  function ve(d, h) {
    return typeof d == "object" && d !== null && d.key != null ? pe("" + d.key) : h.toString(36);
  }
  function de(d, h, y, j, N) {
    var F = typeof d;
    (F === "undefined" || F === "boolean") && (d = null);
    var b = !1;
    if (d === null) b = !0;
    else switch (F) {
      case "string":
      case "number":
        b = !0;
        break;
      case "object":
        switch (d.$$typeof) {
          case o:
          case c:
            b = !0;
        }
    }
    if (b) return b = d, N = N(b), d = j === "" ? "." + ve(b, 0) : j, ne(N) ? (y = "", d != null && (y = d.replace(Ce, "$&/") + "/"), de(N, h, y, "", function(re) {
      return re;
    })) : N != null && (J(N) && (N = ue(N, y + (!N.key || b && b.key === N.key ? "" : ("" + N.key).replace(Ce, "$&/") + "/") + d)), h.push(N)), 1;
    if (b = 0, j = j === "" ? "." : j + ":", ne(d)) for (var le = 0; le < d.length; le++) {
      F = d[le];
      var te = j + ve(F, le);
      b += de(F, h, y, te, N);
    }
    else if (te = oe(d), typeof te == "function") for (d = te.call(d), le = 0; !(F = d.next()).done; ) F = F.value, te = j + ve(F, le++), b += de(F, h, y, te, N);
    else if (F === "object") throw h = String(d), Error("Objects are not valid as a React child (found: " + (h === "[object Object]" ? "object with keys {" + Object.keys(d).join(", ") + "}" : h) + "). If you meant to render a collection of children, use an array instead.");
    return b;
  }
  function Re(d, h, y) {
    if (d == null) return d;
    var j = [], N = 0;
    return de(d, j, "", "", function(F) {
      return h.call(y, F, N++);
    }), j;
  }
  function Ee(d) {
    if (d._status === -1) {
      var h = d._result;
      h = h(), h.then(function(y) {
        (d._status === 0 || d._status === -1) && (d._status = 1, d._result = y);
      }, function(y) {
        (d._status === 0 || d._status === -1) && (d._status = 2, d._result = y);
      }), d._status === -1 && (d._status = 0, d._result = h);
    }
    if (d._status === 1) return d._result.default;
    throw d._result;
  }
  var ae = { current: null }, z = { transition: null }, Z = { ReactCurrentDispatcher: ae, ReactCurrentBatchConfig: z, ReactCurrentOwner: ge };
  function O() {
    throw Error("act(...) is not supported in production builds of React.");
  }
  return we.Children = { map: Re, forEach: function(d, h, y) {
    Re(d, function() {
      h.apply(this, arguments);
    }, y);
  }, count: function(d) {
    var h = 0;
    return Re(d, function() {
      h++;
    }), h;
  }, toArray: function(d) {
    return Re(d, function(h) {
      return h;
    }) || [];
  }, only: function(d) {
    if (!J(d)) throw Error("React.Children.only expected to receive a single React element child.");
    return d;
  } }, we.Component = Y, we.Fragment = u, we.Profiler = S, we.PureComponent = me, we.StrictMode = x, we.Suspense = A, we.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = Z, we.act = O, we.cloneElement = function(d, h, y) {
    if (d == null) throw Error("React.cloneElement(...): The argument must be a React element, but you passed " + d + ".");
    var j = R({}, d.props), N = d.key, F = d.ref, b = d._owner;
    if (h != null) {
      if (h.ref !== void 0 && (F = h.ref, b = ge.current), h.key !== void 0 && (N = "" + h.key), d.type && d.type.defaultProps) var le = d.type.defaultProps;
      for (te in h) G.call(h, te) && !U.hasOwnProperty(te) && (j[te] = h[te] === void 0 && le !== void 0 ? le[te] : h[te]);
    }
    var te = arguments.length - 2;
    if (te === 1) j.children = y;
    else if (1 < te) {
      le = Array(te);
      for (var re = 0; re < te; re++) le[re] = arguments[re + 2];
      j.children = le;
    }
    return { $$typeof: o, type: d.type, key: N, ref: F, props: j, _owner: b };
  }, we.createContext = function(d) {
    return d = { $$typeof: T, _currentValue: d, _currentValue2: d, _threadCount: 0, Provider: null, Consumer: null, _defaultValue: null, _globalName: null }, d.Provider = { $$typeof: w, _context: d }, d.Consumer = d;
  }, we.createElement = C, we.createFactory = function(d) {
    var h = C.bind(null, d);
    return h.type = d, h;
  }, we.createRef = function() {
    return { current: null };
  }, we.forwardRef = function(d) {
    return { $$typeof: H, render: d };
  }, we.isValidElement = J, we.lazy = function(d) {
    return { $$typeof: V, _payload: { _status: -1, _result: d }, _init: Ee };
  }, we.memo = function(d, h) {
    return { $$typeof: I, type: d, compare: h === void 0 ? null : h };
  }, we.startTransition = function(d) {
    var h = z.transition;
    z.transition = {};
    try {
      d();
    } finally {
      z.transition = h;
    }
  }, we.unstable_act = O, we.useCallback = function(d, h) {
    return ae.current.useCallback(d, h);
  }, we.useContext = function(d) {
    return ae.current.useContext(d);
  }, we.useDebugValue = function() {
  }, we.useDeferredValue = function(d) {
    return ae.current.useDeferredValue(d);
  }, we.useEffect = function(d, h) {
    return ae.current.useEffect(d, h);
  }, we.useId = function() {
    return ae.current.useId();
  }, we.useImperativeHandle = function(d, h, y) {
    return ae.current.useImperativeHandle(d, h, y);
  }, we.useInsertionEffect = function(d, h) {
    return ae.current.useInsertionEffect(d, h);
  }, we.useLayoutEffect = function(d, h) {
    return ae.current.useLayoutEffect(d, h);
  }, we.useMemo = function(d, h) {
    return ae.current.useMemo(d, h);
  }, we.useReducer = function(d, h, y) {
    return ae.current.useReducer(d, h, y);
  }, we.useRef = function(d) {
    return ae.current.useRef(d);
  }, we.useState = function(d) {
    return ae.current.useState(d);
  }, we.useSyncExternalStore = function(d, h, y) {
    return ae.current.useSyncExternalStore(d, h, y);
  }, we.useTransition = function() {
    return ae.current.useTransition();
  }, we.version = "18.3.1", we;
}
var sc;
function To() {
  return sc || (sc = 1, ko.exports = Ef()), ko.exports;
}
/**
 * @license React
 * react-jsx-runtime.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var oc;
function _f() {
  if (oc) return kl;
  oc = 1;
  var o = To(), c = Symbol.for("react.element"), u = Symbol.for("react.fragment"), x = Object.prototype.hasOwnProperty, S = o.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED.ReactCurrentOwner, w = { key: !0, ref: !0, __self: !0, __source: !0 };
  function T(H, A, I) {
    var V, ee = {}, oe = null, B = null;
    I !== void 0 && (oe = "" + I), A.key !== void 0 && (oe = "" + A.key), A.ref !== void 0 && (B = A.ref);
    for (V in A) x.call(A, V) && !w.hasOwnProperty(V) && (ee[V] = A[V]);
    if (H && H.defaultProps) for (V in A = H.defaultProps, A) ee[V] === void 0 && (ee[V] = A[V]);
    return { $$typeof: c, type: H, key: oe, ref: B, props: ee, _owner: S.current };
  }
  return kl.Fragment = u, kl.jsx = T, kl.jsxs = T, kl;
}
var ac;
function Mf() {
  return ac || (ac = 1, xo.exports = _f()), xo.exports;
}
var s = Mf(), P = To(), Ti = {}, So = { exports: {} }, Ct = {}, jo = { exports: {} }, No = {};
/**
 * @license React
 * scheduler.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var uc;
function Rf() {
  return uc || (uc = 1, (function(o) {
    function c(z, Z) {
      var O = z.length;
      z.push(Z);
      e: for (; 0 < O; ) {
        var d = O - 1 >>> 1, h = z[d];
        if (0 < S(h, Z)) z[d] = Z, z[O] = h, O = d;
        else break e;
      }
    }
    function u(z) {
      return z.length === 0 ? null : z[0];
    }
    function x(z) {
      if (z.length === 0) return null;
      var Z = z[0], O = z.pop();
      if (O !== Z) {
        z[0] = O;
        e: for (var d = 0, h = z.length, y = h >>> 1; d < y; ) {
          var j = 2 * (d + 1) - 1, N = z[j], F = j + 1, b = z[F];
          if (0 > S(N, O)) F < h && 0 > S(b, N) ? (z[d] = b, z[F] = O, d = F) : (z[d] = N, z[j] = O, d = j);
          else if (F < h && 0 > S(b, O)) z[d] = b, z[F] = O, d = F;
          else break e;
        }
      }
      return Z;
    }
    function S(z, Z) {
      var O = z.sortIndex - Z.sortIndex;
      return O !== 0 ? O : z.id - Z.id;
    }
    if (typeof performance == "object" && typeof performance.now == "function") {
      var w = performance;
      o.unstable_now = function() {
        return w.now();
      };
    } else {
      var T = Date, H = T.now();
      o.unstable_now = function() {
        return T.now() - H;
      };
    }
    var A = [], I = [], V = 1, ee = null, oe = 3, B = !1, R = !1, Q = !1, Y = typeof setTimeout == "function" ? setTimeout : null, Ne = typeof clearTimeout == "function" ? clearTimeout : null, me = typeof setImmediate < "u" ? setImmediate : null;
    typeof navigator < "u" && navigator.scheduling !== void 0 && navigator.scheduling.isInputPending !== void 0 && navigator.scheduling.isInputPending.bind(navigator.scheduling);
    function Me(z) {
      for (var Z = u(I); Z !== null; ) {
        if (Z.callback === null) x(I);
        else if (Z.startTime <= z) x(I), Z.sortIndex = Z.expirationTime, c(A, Z);
        else break;
        Z = u(I);
      }
    }
    function ne(z) {
      if (Q = !1, Me(z), !R) if (u(A) !== null) R = !0, Ee(G);
      else {
        var Z = u(I);
        Z !== null && ae(ne, Z.startTime - z);
      }
    }
    function G(z, Z) {
      R = !1, Q && (Q = !1, Ne(C), C = -1), B = !0;
      var O = oe;
      try {
        for (Me(Z), ee = u(A); ee !== null && (!(ee.expirationTime > Z) || z && !pe()); ) {
          var d = ee.callback;
          if (typeof d == "function") {
            ee.callback = null, oe = ee.priorityLevel;
            var h = d(ee.expirationTime <= Z);
            Z = o.unstable_now(), typeof h == "function" ? ee.callback = h : ee === u(A) && x(A), Me(Z);
          } else x(A);
          ee = u(A);
        }
        if (ee !== null) var y = !0;
        else {
          var j = u(I);
          j !== null && ae(ne, j.startTime - Z), y = !1;
        }
        return y;
      } finally {
        ee = null, oe = O, B = !1;
      }
    }
    var ge = !1, U = null, C = -1, ue = 5, J = -1;
    function pe() {
      return !(o.unstable_now() - J < ue);
    }
    function Ce() {
      if (U !== null) {
        var z = o.unstable_now();
        J = z;
        var Z = !0;
        try {
          Z = U(!0, z);
        } finally {
          Z ? ve() : (ge = !1, U = null);
        }
      } else ge = !1;
    }
    var ve;
    if (typeof me == "function") ve = function() {
      me(Ce);
    };
    else if (typeof MessageChannel < "u") {
      var de = new MessageChannel(), Re = de.port2;
      de.port1.onmessage = Ce, ve = function() {
        Re.postMessage(null);
      };
    } else ve = function() {
      Y(Ce, 0);
    };
    function Ee(z) {
      U = z, ge || (ge = !0, ve());
    }
    function ae(z, Z) {
      C = Y(function() {
        z(o.unstable_now());
      }, Z);
    }
    o.unstable_IdlePriority = 5, o.unstable_ImmediatePriority = 1, o.unstable_LowPriority = 4, o.unstable_NormalPriority = 3, o.unstable_Profiling = null, o.unstable_UserBlockingPriority = 2, o.unstable_cancelCallback = function(z) {
      z.callback = null;
    }, o.unstable_continueExecution = function() {
      R || B || (R = !0, Ee(G));
    }, o.unstable_forceFrameRate = function(z) {
      0 > z || 125 < z ? console.error("forceFrameRate takes a positive int between 0 and 125, forcing frame rates higher than 125 fps is not supported") : ue = 0 < z ? Math.floor(1e3 / z) : 5;
    }, o.unstable_getCurrentPriorityLevel = function() {
      return oe;
    }, o.unstable_getFirstCallbackNode = function() {
      return u(A);
    }, o.unstable_next = function(z) {
      switch (oe) {
        case 1:
        case 2:
        case 3:
          var Z = 3;
          break;
        default:
          Z = oe;
      }
      var O = oe;
      oe = Z;
      try {
        return z();
      } finally {
        oe = O;
      }
    }, o.unstable_pauseExecution = function() {
    }, o.unstable_requestPaint = function() {
    }, o.unstable_runWithPriority = function(z, Z) {
      switch (z) {
        case 1:
        case 2:
        case 3:
        case 4:
        case 5:
          break;
        default:
          z = 3;
      }
      var O = oe;
      oe = z;
      try {
        return Z();
      } finally {
        oe = O;
      }
    }, o.unstable_scheduleCallback = function(z, Z, O) {
      var d = o.unstable_now();
      switch (typeof O == "object" && O !== null ? (O = O.delay, O = typeof O == "number" && 0 < O ? d + O : d) : O = d, z) {
        case 1:
          var h = -1;
          break;
        case 2:
          h = 250;
          break;
        case 5:
          h = 1073741823;
          break;
        case 4:
          h = 1e4;
          break;
        default:
          h = 5e3;
      }
      return h = O + h, z = { id: V++, callback: Z, priorityLevel: z, startTime: O, expirationTime: h, sortIndex: -1 }, O > d ? (z.sortIndex = O, c(I, z), u(A) === null && z === u(I) && (Q ? (Ne(C), C = -1) : Q = !0, ae(ne, O - d))) : (z.sortIndex = h, c(A, z), R || B || (R = !0, Ee(G))), z;
    }, o.unstable_shouldYield = pe, o.unstable_wrapCallback = function(z) {
      var Z = oe;
      return function() {
        var O = oe;
        oe = Z;
        try {
          return z.apply(this, arguments);
        } finally {
          oe = O;
        }
      };
    };
  })(No)), No;
}
var cc;
function Pf() {
  return cc || (cc = 1, jo.exports = Rf()), jo.exports;
}
/**
 * @license React
 * react-dom.production.min.js
 *
 * Copyright (c) Facebook, Inc. and its affiliates.
 *
 * This source code is licensed under the MIT license found in the
 * LICENSE file in the root directory of this source tree.
 */
var dc;
function Lf() {
  if (dc) return Ct;
  dc = 1;
  var o = To(), c = Pf();
  function u(e) {
    for (var t = "https://reactjs.org/docs/error-decoder.html?invariant=" + e, n = 1; n < arguments.length; n++) t += "&args[]=" + encodeURIComponent(arguments[n]);
    return "Minified React error #" + e + "; visit " + t + " for the full message or use the non-minified dev environment for full errors and additional helpful warnings.";
  }
  var x = /* @__PURE__ */ new Set(), S = {};
  function w(e, t) {
    T(e, t), T(e + "Capture", t);
  }
  function T(e, t) {
    for (S[e] = t, e = 0; e < t.length; e++) x.add(t[e]);
  }
  var H = !(typeof window > "u" || typeof window.document > "u" || typeof window.document.createElement > "u"), A = Object.prototype.hasOwnProperty, I = /^[:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD][:A-Z_a-z\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u02FF\u0370-\u037D\u037F-\u1FFF\u200C-\u200D\u2070-\u218F\u2C00-\u2FEF\u3001-\uD7FF\uF900-\uFDCF\uFDF0-\uFFFD\-.0-9\u00B7\u0300-\u036F\u203F-\u2040]*$/, V = {}, ee = {};
  function oe(e) {
    return A.call(ee, e) ? !0 : A.call(V, e) ? !1 : I.test(e) ? ee[e] = !0 : (V[e] = !0, !1);
  }
  function B(e, t, n, r) {
    if (n !== null && n.type === 0) return !1;
    switch (typeof t) {
      case "function":
      case "symbol":
        return !0;
      case "boolean":
        return r ? !1 : n !== null ? !n.acceptsBooleans : (e = e.toLowerCase().slice(0, 5), e !== "data-" && e !== "aria-");
      default:
        return !1;
    }
  }
  function R(e, t, n, r) {
    if (t === null || typeof t > "u" || B(e, t, n, r)) return !0;
    if (r) return !1;
    if (n !== null) switch (n.type) {
      case 3:
        return !t;
      case 4:
        return t === !1;
      case 5:
        return isNaN(t);
      case 6:
        return isNaN(t) || 1 > t;
    }
    return !1;
  }
  function Q(e, t, n, r, l, i, a) {
    this.acceptsBooleans = t === 2 || t === 3 || t === 4, this.attributeName = r, this.attributeNamespace = l, this.mustUseProperty = n, this.propertyName = e, this.type = t, this.sanitizeURL = i, this.removeEmptyString = a;
  }
  var Y = {};
  "children dangerouslySetInnerHTML defaultValue defaultChecked innerHTML suppressContentEditableWarning suppressHydrationWarning style".split(" ").forEach(function(e) {
    Y[e] = new Q(e, 0, !1, e, null, !1, !1);
  }), [["acceptCharset", "accept-charset"], ["className", "class"], ["htmlFor", "for"], ["httpEquiv", "http-equiv"]].forEach(function(e) {
    var t = e[0];
    Y[t] = new Q(t, 1, !1, e[1], null, !1, !1);
  }), ["contentEditable", "draggable", "spellCheck", "value"].forEach(function(e) {
    Y[e] = new Q(e, 2, !1, e.toLowerCase(), null, !1, !1);
  }), ["autoReverse", "externalResourcesRequired", "focusable", "preserveAlpha"].forEach(function(e) {
    Y[e] = new Q(e, 2, !1, e, null, !1, !1);
  }), "allowFullScreen async autoFocus autoPlay controls default defer disabled disablePictureInPicture disableRemotePlayback formNoValidate hidden loop noModule noValidate open playsInline readOnly required reversed scoped seamless itemScope".split(" ").forEach(function(e) {
    Y[e] = new Q(e, 3, !1, e.toLowerCase(), null, !1, !1);
  }), ["checked", "multiple", "muted", "selected"].forEach(function(e) {
    Y[e] = new Q(e, 3, !0, e, null, !1, !1);
  }), ["capture", "download"].forEach(function(e) {
    Y[e] = new Q(e, 4, !1, e, null, !1, !1);
  }), ["cols", "rows", "size", "span"].forEach(function(e) {
    Y[e] = new Q(e, 6, !1, e, null, !1, !1);
  }), ["rowSpan", "start"].forEach(function(e) {
    Y[e] = new Q(e, 5, !1, e.toLowerCase(), null, !1, !1);
  });
  var Ne = /[\-:]([a-z])/g;
  function me(e) {
    return e[1].toUpperCase();
  }
  "accent-height alignment-baseline arabic-form baseline-shift cap-height clip-path clip-rule color-interpolation color-interpolation-filters color-profile color-rendering dominant-baseline enable-background fill-opacity fill-rule flood-color flood-opacity font-family font-size font-size-adjust font-stretch font-style font-variant font-weight glyph-name glyph-orientation-horizontal glyph-orientation-vertical horiz-adv-x horiz-origin-x image-rendering letter-spacing lighting-color marker-end marker-mid marker-start overline-position overline-thickness paint-order panose-1 pointer-events rendering-intent shape-rendering stop-color stop-opacity strikethrough-position strikethrough-thickness stroke-dasharray stroke-dashoffset stroke-linecap stroke-linejoin stroke-miterlimit stroke-opacity stroke-width text-anchor text-decoration text-rendering underline-position underline-thickness unicode-bidi unicode-range units-per-em v-alphabetic v-hanging v-ideographic v-mathematical vector-effect vert-adv-y vert-origin-x vert-origin-y word-spacing writing-mode xmlns:xlink x-height".split(" ").forEach(function(e) {
    var t = e.replace(
      Ne,
      me
    );
    Y[t] = new Q(t, 1, !1, e, null, !1, !1);
  }), "xlink:actuate xlink:arcrole xlink:role xlink:show xlink:title xlink:type".split(" ").forEach(function(e) {
    var t = e.replace(Ne, me);
    Y[t] = new Q(t, 1, !1, e, "http://www.w3.org/1999/xlink", !1, !1);
  }), ["xml:base", "xml:lang", "xml:space"].forEach(function(e) {
    var t = e.replace(Ne, me);
    Y[t] = new Q(t, 1, !1, e, "http://www.w3.org/XML/1998/namespace", !1, !1);
  }), ["tabIndex", "crossOrigin"].forEach(function(e) {
    Y[e] = new Q(e, 1, !1, e.toLowerCase(), null, !1, !1);
  }), Y.xlinkHref = new Q("xlinkHref", 1, !1, "xlink:href", "http://www.w3.org/1999/xlink", !0, !1), ["src", "href", "action", "formAction"].forEach(function(e) {
    Y[e] = new Q(e, 1, !1, e.toLowerCase(), null, !0, !0);
  });
  function Me(e, t, n, r) {
    var l = Y.hasOwnProperty(t) ? Y[t] : null;
    (l !== null ? l.type !== 0 : r || !(2 < t.length) || t[0] !== "o" && t[0] !== "O" || t[1] !== "n" && t[1] !== "N") && (R(t, n, l, r) && (n = null), r || l === null ? oe(t) && (n === null ? e.removeAttribute(t) : e.setAttribute(t, "" + n)) : l.mustUseProperty ? e[l.propertyName] = n === null ? l.type === 3 ? !1 : "" : n : (t = l.attributeName, r = l.attributeNamespace, n === null ? e.removeAttribute(t) : (l = l.type, n = l === 3 || l === 4 && n === !0 ? "" : "" + n, r ? e.setAttributeNS(r, t, n) : e.setAttribute(t, n))));
  }
  var ne = o.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED, G = Symbol.for("react.element"), ge = Symbol.for("react.portal"), U = Symbol.for("react.fragment"), C = Symbol.for("react.strict_mode"), ue = Symbol.for("react.profiler"), J = Symbol.for("react.provider"), pe = Symbol.for("react.context"), Ce = Symbol.for("react.forward_ref"), ve = Symbol.for("react.suspense"), de = Symbol.for("react.suspense_list"), Re = Symbol.for("react.memo"), Ee = Symbol.for("react.lazy"), ae = Symbol.for("react.offscreen"), z = Symbol.iterator;
  function Z(e) {
    return e === null || typeof e != "object" ? null : (e = z && e[z] || e["@@iterator"], typeof e == "function" ? e : null);
  }
  var O = Object.assign, d;
  function h(e) {
    if (d === void 0) try {
      throw Error();
    } catch (n) {
      var t = n.stack.trim().match(/\n( *(at )?)/);
      d = t && t[1] || "";
    }
    return `
` + d + e;
  }
  var y = !1;
  function j(e, t) {
    if (!e || y) return "";
    y = !0;
    var n = Error.prepareStackTrace;
    Error.prepareStackTrace = void 0;
    try {
      if (t) if (t = function() {
        throw Error();
      }, Object.defineProperty(t.prototype, "props", { set: function() {
        throw Error();
      } }), typeof Reflect == "object" && Reflect.construct) {
        try {
          Reflect.construct(t, []);
        } catch (k) {
          var r = k;
        }
        Reflect.construct(e, [], t);
      } else {
        try {
          t.call();
        } catch (k) {
          r = k;
        }
        e.call(t.prototype);
      }
      else {
        try {
          throw Error();
        } catch (k) {
          r = k;
        }
        e();
      }
    } catch (k) {
      if (k && r && typeof k.stack == "string") {
        for (var l = k.stack.split(`
`), i = r.stack.split(`
`), a = l.length - 1, f = i.length - 1; 1 <= a && 0 <= f && l[a] !== i[f]; ) f--;
        for (; 1 <= a && 0 <= f; a--, f--) if (l[a] !== i[f]) {
          if (a !== 1 || f !== 1)
            do
              if (a--, f--, 0 > f || l[a] !== i[f]) {
                var p = `
` + l[a].replace(" at new ", " at ");
                return e.displayName && p.includes("<anonymous>") && (p = p.replace("<anonymous>", e.displayName)), p;
              }
            while (1 <= a && 0 <= f);
          break;
        }
      }
    } finally {
      y = !1, Error.prepareStackTrace = n;
    }
    return (e = e ? e.displayName || e.name : "") ? h(e) : "";
  }
  function N(e) {
    switch (e.tag) {
      case 5:
        return h(e.type);
      case 16:
        return h("Lazy");
      case 13:
        return h("Suspense");
      case 19:
        return h("SuspenseList");
      case 0:
      case 2:
      case 15:
        return e = j(e.type, !1), e;
      case 11:
        return e = j(e.type.render, !1), e;
      case 1:
        return e = j(e.type, !0), e;
      default:
        return "";
    }
  }
  function F(e) {
    if (e == null) return null;
    if (typeof e == "function") return e.displayName || e.name || null;
    if (typeof e == "string") return e;
    switch (e) {
      case U:
        return "Fragment";
      case ge:
        return "Portal";
      case ue:
        return "Profiler";
      case C:
        return "StrictMode";
      case ve:
        return "Suspense";
      case de:
        return "SuspenseList";
    }
    if (typeof e == "object") switch (e.$$typeof) {
      case pe:
        return (e.displayName || "Context") + ".Consumer";
      case J:
        return (e._context.displayName || "Context") + ".Provider";
      case Ce:
        var t = e.render;
        return e = e.displayName, e || (e = t.displayName || t.name || "", e = e !== "" ? "ForwardRef(" + e + ")" : "ForwardRef"), e;
      case Re:
        return t = e.displayName || null, t !== null ? t : F(e.type) || "Memo";
      case Ee:
        t = e._payload, e = e._init;
        try {
          return F(e(t));
        } catch {
        }
    }
    return null;
  }
  function b(e) {
    var t = e.type;
    switch (e.tag) {
      case 24:
        return "Cache";
      case 9:
        return (t.displayName || "Context") + ".Consumer";
      case 10:
        return (t._context.displayName || "Context") + ".Provider";
      case 18:
        return "DehydratedFragment";
      case 11:
        return e = t.render, e = e.displayName || e.name || "", t.displayName || (e !== "" ? "ForwardRef(" + e + ")" : "ForwardRef");
      case 7:
        return "Fragment";
      case 5:
        return t;
      case 4:
        return "Portal";
      case 3:
        return "Root";
      case 6:
        return "Text";
      case 16:
        return F(t);
      case 8:
        return t === C ? "StrictMode" : "Mode";
      case 22:
        return "Offscreen";
      case 12:
        return "Profiler";
      case 21:
        return "Scope";
      case 13:
        return "Suspense";
      case 19:
        return "SuspenseList";
      case 25:
        return "TracingMarker";
      case 1:
      case 0:
      case 17:
      case 2:
      case 14:
      case 15:
        if (typeof t == "function") return t.displayName || t.name || null;
        if (typeof t == "string") return t;
    }
    return null;
  }
  function le(e) {
    switch (typeof e) {
      case "boolean":
      case "number":
      case "string":
      case "undefined":
        return e;
      case "object":
        return e;
      default:
        return "";
    }
  }
  function te(e) {
    var t = e.type;
    return (e = e.nodeName) && e.toLowerCase() === "input" && (t === "checkbox" || t === "radio");
  }
  function re(e) {
    var t = te(e) ? "checked" : "value", n = Object.getOwnPropertyDescriptor(e.constructor.prototype, t), r = "" + e[t];
    if (!e.hasOwnProperty(t) && typeof n < "u" && typeof n.get == "function" && typeof n.set == "function") {
      var l = n.get, i = n.set;
      return Object.defineProperty(e, t, { configurable: !0, get: function() {
        return l.call(this);
      }, set: function(a) {
        r = "" + a, i.call(this, a);
      } }), Object.defineProperty(e, t, { enumerable: n.enumerable }), { getValue: function() {
        return r;
      }, setValue: function(a) {
        r = "" + a;
      }, stopTracking: function() {
        e._valueTracker = null, delete e[t];
      } };
    }
  }
  function he(e) {
    e._valueTracker || (e._valueTracker = re(e));
  }
  function xe(e) {
    if (!e) return !1;
    var t = e._valueTracker;
    if (!t) return !0;
    var n = t.getValue(), r = "";
    return e && (r = te(e) ? e.checked ? "true" : "false" : e.value), e = r, e !== n ? (t.setValue(e), !0) : !1;
  }
  function ze(e) {
    if (e = e || (typeof document < "u" ? document : void 0), typeof e > "u") return null;
    try {
      return e.activeElement || e.body;
    } catch {
      return e.body;
    }
  }
  function Ge(e, t) {
    var n = t.checked;
    return O({}, t, { defaultChecked: void 0, defaultValue: void 0, value: void 0, checked: n ?? e._wrapperState.initialChecked });
  }
  function Pe(e, t) {
    var n = t.defaultValue == null ? "" : t.defaultValue, r = t.checked != null ? t.checked : t.defaultChecked;
    n = le(t.value != null ? t.value : n), e._wrapperState = { initialChecked: r, initialValue: n, controlled: t.type === "checkbox" || t.type === "radio" ? t.checked != null : t.value != null };
  }
  function sn(e, t) {
    t = t.checked, t != null && Me(e, "checked", t, !1);
  }
  function Oe(e, t) {
    sn(e, t);
    var n = le(t.value), r = t.type;
    if (n != null) r === "number" ? (n === 0 && e.value === "" || e.value != n) && (e.value = "" + n) : e.value !== "" + n && (e.value = "" + n);
    else if (r === "submit" || r === "reset") {
      e.removeAttribute("value");
      return;
    }
    t.hasOwnProperty("value") ? De(e, t.type, n) : t.hasOwnProperty("defaultValue") && De(e, t.type, le(t.defaultValue)), t.checked == null && t.defaultChecked != null && (e.defaultChecked = !!t.defaultChecked);
  }
  function rt(e, t, n) {
    if (t.hasOwnProperty("value") || t.hasOwnProperty("defaultValue")) {
      var r = t.type;
      if (!(r !== "submit" && r !== "reset" || t.value !== void 0 && t.value !== null)) return;
      t = "" + e._wrapperState.initialValue, n || t === e.value || (e.value = t), e.defaultValue = t;
    }
    n = e.name, n !== "" && (e.name = ""), e.defaultChecked = !!e._wrapperState.initialChecked, n !== "" && (e.name = n);
  }
  function De(e, t, n) {
    (t !== "number" || ze(e.ownerDocument) !== e) && (n == null ? e.defaultValue = "" + e._wrapperState.initialValue : e.defaultValue !== "" + n && (e.defaultValue = "" + n));
  }
  var ke = Array.isArray;
  function mt(e, t, n, r) {
    if (e = e.options, t) {
      t = {};
      for (var l = 0; l < n.length; l++) t["$" + n[l]] = !0;
      for (n = 0; n < e.length; n++) l = t.hasOwnProperty("$" + e[n].value), e[n].selected !== l && (e[n].selected = l), l && r && (e[n].defaultSelected = !0);
    } else {
      for (n = "" + le(n), t = null, l = 0; l < e.length; l++) {
        if (e[l].value === n) {
          e[l].selected = !0, r && (e[l].defaultSelected = !0);
          return;
        }
        t !== null || e[l].disabled || (t = e[l]);
      }
      t !== null && (t.selected = !0);
    }
  }
  function Et(e, t) {
    if (t.dangerouslySetInnerHTML != null) throw Error(u(91));
    return O({}, t, { value: void 0, defaultValue: void 0, children: "" + e._wrapperState.initialValue });
  }
  function $t(e, t) {
    var n = t.value;
    if (n == null) {
      if (n = t.children, t = t.defaultValue, n != null) {
        if (t != null) throw Error(u(92));
        if (ke(n)) {
          if (1 < n.length) throw Error(u(93));
          n = n[0];
        }
        t = n;
      }
      t == null && (t = ""), n = t;
    }
    e._wrapperState = { initialValue: le(n) };
  }
  function Ut(e, t) {
    var n = le(t.value), r = le(t.defaultValue);
    n != null && (n = "" + n, n !== e.value && (e.value = n), t.defaultValue == null && e.defaultValue !== n && (e.defaultValue = n)), r != null && (e.defaultValue = "" + r);
  }
  function on(e) {
    var t = e.textContent;
    t === e._wrapperState.initialValue && t !== "" && t !== null && (e.value = t);
  }
  function vt(e) {
    switch (e) {
      case "svg":
        return "http://www.w3.org/2000/svg";
      case "math":
        return "http://www.w3.org/1998/Math/MathML";
      default:
        return "http://www.w3.org/1999/xhtml";
    }
  }
  function an(e, t) {
    return e == null || e === "http://www.w3.org/1999/xhtml" ? vt(t) : e === "http://www.w3.org/2000/svg" && t === "foreignObject" ? "http://www.w3.org/1999/xhtml" : e;
  }
  var Zt, kn = (function(e) {
    return typeof MSApp < "u" && MSApp.execUnsafeLocalFunction ? function(t, n, r, l) {
      MSApp.execUnsafeLocalFunction(function() {
        return e(t, n, r, l);
      });
    } : e;
  })(function(e, t) {
    if (e.namespaceURI !== "http://www.w3.org/2000/svg" || "innerHTML" in e) e.innerHTML = t;
    else {
      for (Zt = Zt || document.createElement("div"), Zt.innerHTML = "<svg>" + t.valueOf().toString() + "</svg>", t = Zt.firstChild; e.firstChild; ) e.removeChild(e.firstChild);
      for (; t.firstChild; ) e.appendChild(t.firstChild);
    }
  });
  function lt(e, t) {
    if (t) {
      var n = e.firstChild;
      if (n && n === e.lastChild && n.nodeType === 3) {
        n.nodeValue = t;
        return;
      }
    }
    e.textContent = t;
  }
  var qt = {
    animationIterationCount: !0,
    aspectRatio: !0,
    borderImageOutset: !0,
    borderImageSlice: !0,
    borderImageWidth: !0,
    boxFlex: !0,
    boxFlexGroup: !0,
    boxOrdinalGroup: !0,
    columnCount: !0,
    columns: !0,
    flex: !0,
    flexGrow: !0,
    flexPositive: !0,
    flexShrink: !0,
    flexNegative: !0,
    flexOrder: !0,
    gridArea: !0,
    gridRow: !0,
    gridRowEnd: !0,
    gridRowSpan: !0,
    gridRowStart: !0,
    gridColumn: !0,
    gridColumnEnd: !0,
    gridColumnSpan: !0,
    gridColumnStart: !0,
    fontWeight: !0,
    lineClamp: !0,
    lineHeight: !0,
    opacity: !0,
    order: !0,
    orphans: !0,
    tabSize: !0,
    widows: !0,
    zIndex: !0,
    zoom: !0,
    fillOpacity: !0,
    floodOpacity: !0,
    stopOpacity: !0,
    strokeDasharray: !0,
    strokeDashoffset: !0,
    strokeMiterlimit: !0,
    strokeOpacity: !0,
    strokeWidth: !0
  }, Fi = ["Webkit", "ms", "Moz", "O"];
  Object.keys(qt).forEach(function(e) {
    Fi.forEach(function(t) {
      t = t + e.charAt(0).toUpperCase() + e.substring(1), qt[t] = qt[e];
    });
  });
  function Ir(e, t, n) {
    return t == null || typeof t == "boolean" || t === "" ? "" : n || typeof t != "number" || t === 0 || qt.hasOwnProperty(e) && qt[e] ? ("" + t).trim() : t + "px";
  }
  function un(e, t) {
    e = e.style;
    for (var n in t) if (t.hasOwnProperty(n)) {
      var r = n.indexOf("--") === 0, l = Ir(n, t[n], r);
      n === "float" && (n = "cssFloat"), r ? e.setProperty(n, l) : e[n] = l;
    }
  }
  var Vn = O({ menuitem: !0 }, { area: !0, base: !0, br: !0, col: !0, embed: !0, hr: !0, img: !0, input: !0, keygen: !0, link: !0, meta: !0, param: !0, source: !0, track: !0, wbr: !0 });
  function cn(e, t) {
    if (t) {
      if (Vn[e] && (t.children != null || t.dangerouslySetInnerHTML != null)) throw Error(u(137, e));
      if (t.dangerouslySetInnerHTML != null) {
        if (t.children != null) throw Error(u(60));
        if (typeof t.dangerouslySetInnerHTML != "object" || !("__html" in t.dangerouslySetInnerHTML)) throw Error(u(61));
      }
      if (t.style != null && typeof t.style != "object") throw Error(u(62));
    }
  }
  function dn(e, t) {
    if (e.indexOf("-") === -1) return typeof t.is == "string";
    switch (e) {
      case "annotation-xml":
      case "color-profile":
      case "font-face":
      case "font-face-src":
      case "font-face-uri":
      case "font-face-format":
      case "font-face-name":
      case "missing-glyph":
        return !1;
      default:
        return !0;
    }
  }
  var Jt = null;
  function Bt(e) {
    return e = e.target || e.srcElement || window, e.correspondingUseElement && (e = e.correspondingUseElement), e.nodeType === 3 ? e.parentNode : e;
  }
  var Qn = null, yt = null, Wt = null;
  function sr(e) {
    if (e = sl(e)) {
      if (typeof Qn != "function") throw Error(u(280));
      var t = e.stateNode;
      t && (t = Yl(t), Qn(e.stateNode, e.type, t));
    }
  }
  function Fr(e) {
    yt ? Wt ? Wt.push(e) : Wt = [e] : yt = e;
  }
  function Nl() {
    if (yt) {
      var e = yt, t = Wt;
      if (Wt = yt = null, sr(e), t) for (e = 0; e < t.length; e++) sr(t[e]);
    }
  }
  function Cl(e, t) {
    return e(t);
  }
  function D() {
  }
  var ye = !1;
  function fe(e, t, n) {
    if (ye) return e(t, n);
    ye = !0;
    try {
      return Cl(e, t, n);
    } finally {
      ye = !1, (yt !== null || Wt !== null) && (D(), Nl());
    }
  }
  function Ue(e, t) {
    var n = e.stateNode;
    if (n === null) return null;
    var r = Yl(n);
    if (r === null) return null;
    n = r[t];
    e: switch (t) {
      case "onClick":
      case "onClickCapture":
      case "onDoubleClick":
      case "onDoubleClickCapture":
      case "onMouseDown":
      case "onMouseDownCapture":
      case "onMouseMove":
      case "onMouseMoveCapture":
      case "onMouseUp":
      case "onMouseUpCapture":
      case "onMouseEnter":
        (r = !r.disabled) || (e = e.type, r = !(e === "button" || e === "input" || e === "select" || e === "textarea")), e = !r;
        break e;
      default:
        e = !1;
    }
    if (e) return null;
    if (n && typeof n != "function") throw Error(u(231, t, typeof n));
    return n;
  }
  var Ae = !1;
  if (H) try {
    var it = {};
    Object.defineProperty(it, "passive", { get: function() {
      Ae = !0;
    } }), window.addEventListener("test", it, it), window.removeEventListener("test", it, it);
  } catch {
    Ae = !1;
  }
  function _t(e, t, n, r, l, i, a, f, p) {
    var k = Array.prototype.slice.call(arguments, 3);
    try {
      t.apply(n, k);
    } catch (_) {
      this.onError(_);
    }
  }
  var ft = !1, Se = null, Je = !1, bt = null, Sn = { onError: function(e) {
    ft = !0, Se = e;
  } };
  function jn(e, t, n, r, l, i, a, f, p) {
    ft = !1, Se = null, _t.apply(Sn, arguments);
  }
  function or(e, t, n, r, l, i, a, f, p) {
    if (jn.apply(this, arguments), ft) {
      if (ft) {
        var k = Se;
        ft = !1, Se = null;
      } else throw Error(u(198));
      Je || (Je = !0, bt = k);
    }
  }
  function gt(e) {
    var t = e, n = e;
    if (e.alternate) for (; t.return; ) t = t.return;
    else {
      e = t;
      do
        t = e, (t.flags & 4098) !== 0 && (n = t.return), e = t.return;
      while (e);
    }
    return t.tag === 3 ? n : null;
  }
  function ar(e) {
    if (e.tag === 13) {
      var t = e.memoizedState;
      if (t === null && (e = e.alternate, e !== null && (t = e.memoizedState)), t !== null) return t.dehydrated;
    }
    return null;
  }
  function ur(e) {
    if (gt(e) !== e) throw Error(u(188));
  }
  function El(e) {
    var t = e.alternate;
    if (!t) {
      if (t = gt(e), t === null) throw Error(u(188));
      return t !== e ? null : e;
    }
    for (var n = e, r = t; ; ) {
      var l = n.return;
      if (l === null) break;
      var i = l.alternate;
      if (i === null) {
        if (r = l.return, r !== null) {
          n = r;
          continue;
        }
        break;
      }
      if (l.child === i.child) {
        for (i = l.child; i; ) {
          if (i === n) return ur(l), e;
          if (i === r) return ur(l), t;
          i = i.sibling;
        }
        throw Error(u(188));
      }
      if (n.return !== r.return) n = l, r = i;
      else {
        for (var a = !1, f = l.child; f; ) {
          if (f === n) {
            a = !0, n = l, r = i;
            break;
          }
          if (f === r) {
            a = !0, r = l, n = i;
            break;
          }
          f = f.sibling;
        }
        if (!a) {
          for (f = i.child; f; ) {
            if (f === n) {
              a = !0, n = i, r = l;
              break;
            }
            if (f === r) {
              a = !0, r = i, n = l;
              break;
            }
            f = f.sibling;
          }
          if (!a) throw Error(u(189));
        }
      }
      if (n.alternate !== r) throw Error(u(190));
    }
    if (n.tag !== 3) throw Error(u(188));
    return n.stateNode.current === n ? e : t;
  }
  function $r(e) {
    return e = El(e), e !== null ? Ur(e) : null;
  }
  function Ur(e) {
    if (e.tag === 5 || e.tag === 6) return e;
    for (e = e.child; e !== null; ) {
      var t = Ur(e);
      if (t !== null) return t;
      e = e.sibling;
    }
    return null;
  }
  var Br = c.unstable_scheduleCallback, Le = c.unstable_cancelCallback, wt = c.unstable_shouldYield, fn = c.unstable_requestPaint, Ke = c.unstable_now, Dc = c.unstable_getCurrentPriorityLevel, $i = c.unstable_ImmediatePriority, Ao = c.unstable_UserBlockingPriority, _l = c.unstable_NormalPriority, Ic = c.unstable_LowPriority, Oo = c.unstable_IdlePriority, Ml = null, en = null;
  function Fc(e) {
    if (en && typeof en.onCommitFiberRoot == "function") try {
      en.onCommitFiberRoot(Ml, e, void 0, (e.current.flags & 128) === 128);
    } catch {
    }
  }
  var Ht = Math.clz32 ? Math.clz32 : Bc, $c = Math.log, Uc = Math.LN2;
  function Bc(e) {
    return e >>>= 0, e === 0 ? 32 : 31 - ($c(e) / Uc | 0) | 0;
  }
  var Rl = 64, Pl = 4194304;
  function Wr(e) {
    switch (e & -e) {
      case 1:
        return 1;
      case 2:
        return 2;
      case 4:
        return 4;
      case 8:
        return 8;
      case 16:
        return 16;
      case 32:
        return 32;
      case 64:
      case 128:
      case 256:
      case 512:
      case 1024:
      case 2048:
      case 4096:
      case 8192:
      case 16384:
      case 32768:
      case 65536:
      case 131072:
      case 262144:
      case 524288:
      case 1048576:
      case 2097152:
        return e & 4194240;
      case 4194304:
      case 8388608:
      case 16777216:
      case 33554432:
      case 67108864:
        return e & 130023424;
      case 134217728:
        return 134217728;
      case 268435456:
        return 268435456;
      case 536870912:
        return 536870912;
      case 1073741824:
        return 1073741824;
      default:
        return e;
    }
  }
  function Ll(e, t) {
    var n = e.pendingLanes;
    if (n === 0) return 0;
    var r = 0, l = e.suspendedLanes, i = e.pingedLanes, a = n & 268435455;
    if (a !== 0) {
      var f = a & ~l;
      f !== 0 ? r = Wr(f) : (i &= a, i !== 0 && (r = Wr(i)));
    } else a = n & ~l, a !== 0 ? r = Wr(a) : i !== 0 && (r = Wr(i));
    if (r === 0) return 0;
    if (t !== 0 && t !== r && (t & l) === 0 && (l = r & -r, i = t & -t, l >= i || l === 16 && (i & 4194240) !== 0)) return t;
    if ((r & 4) !== 0 && (r |= n & 16), t = e.entangledLanes, t !== 0) for (e = e.entanglements, t &= r; 0 < t; ) n = 31 - Ht(t), l = 1 << n, r |= e[n], t &= ~l;
    return r;
  }
  function Wc(e, t) {
    switch (e) {
      case 1:
      case 2:
      case 4:
        return t + 250;
      case 8:
      case 16:
      case 32:
      case 64:
      case 128:
      case 256:
      case 512:
      case 1024:
      case 2048:
      case 4096:
      case 8192:
      case 16384:
      case 32768:
      case 65536:
      case 131072:
      case 262144:
      case 524288:
      case 1048576:
      case 2097152:
        return t + 5e3;
      case 4194304:
      case 8388608:
      case 16777216:
      case 33554432:
      case 67108864:
        return -1;
      case 134217728:
      case 268435456:
      case 536870912:
      case 1073741824:
        return -1;
      default:
        return -1;
    }
  }
  function Hc(e, t) {
    for (var n = e.suspendedLanes, r = e.pingedLanes, l = e.expirationTimes, i = e.pendingLanes; 0 < i; ) {
      var a = 31 - Ht(i), f = 1 << a, p = l[a];
      p === -1 ? ((f & n) === 0 || (f & r) !== 0) && (l[a] = Wc(f, t)) : p <= t && (e.expiredLanes |= f), i &= ~f;
    }
  }
  function Ui(e) {
    return e = e.pendingLanes & -1073741825, e !== 0 ? e : e & 1073741824 ? 1073741824 : 0;
  }
  function Do() {
    var e = Rl;
    return Rl <<= 1, (Rl & 4194240) === 0 && (Rl = 64), e;
  }
  function Bi(e) {
    for (var t = [], n = 0; 31 > n; n++) t.push(e);
    return t;
  }
  function Hr(e, t, n) {
    e.pendingLanes |= t, t !== 536870912 && (e.suspendedLanes = 0, e.pingedLanes = 0), e = e.eventTimes, t = 31 - Ht(t), e[t] = n;
  }
  function Vc(e, t) {
    var n = e.pendingLanes & ~t;
    e.pendingLanes = t, e.suspendedLanes = 0, e.pingedLanes = 0, e.expiredLanes &= t, e.mutableReadLanes &= t, e.entangledLanes &= t, t = e.entanglements;
    var r = e.eventTimes;
    for (e = e.expirationTimes; 0 < n; ) {
      var l = 31 - Ht(n), i = 1 << l;
      t[l] = 0, r[l] = -1, e[l] = -1, n &= ~i;
    }
  }
  function Wi(e, t) {
    var n = e.entangledLanes |= t;
    for (e = e.entanglements; n; ) {
      var r = 31 - Ht(n), l = 1 << r;
      l & t | e[r] & t && (e[r] |= t), n &= ~l;
    }
  }
  var Te = 0;
  function Io(e) {
    return e &= -e, 1 < e ? 4 < e ? (e & 268435455) !== 0 ? 16 : 536870912 : 4 : 1;
  }
  var Fo, Hi, $o, Uo, Bo, Vi = !1, Tl = [], Nn = null, Cn = null, En = null, Vr = /* @__PURE__ */ new Map(), Qr = /* @__PURE__ */ new Map(), _n = [], Qc = "mousedown mouseup touchcancel touchend touchstart auxclick dblclick pointercancel pointerdown pointerup dragend dragstart drop compositionend compositionstart keydown keypress keyup input textInput copy cut paste click change contextmenu reset submit".split(" ");
  function Wo(e, t) {
    switch (e) {
      case "focusin":
      case "focusout":
        Nn = null;
        break;
      case "dragenter":
      case "dragleave":
        Cn = null;
        break;
      case "mouseover":
      case "mouseout":
        En = null;
        break;
      case "pointerover":
      case "pointerout":
        Vr.delete(t.pointerId);
        break;
      case "gotpointercapture":
      case "lostpointercapture":
        Qr.delete(t.pointerId);
    }
  }
  function Kr(e, t, n, r, l, i) {
    return e === null || e.nativeEvent !== i ? (e = { blockedOn: t, domEventName: n, eventSystemFlags: r, nativeEvent: i, targetContainers: [l] }, t !== null && (t = sl(t), t !== null && Hi(t)), e) : (e.eventSystemFlags |= r, t = e.targetContainers, l !== null && t.indexOf(l) === -1 && t.push(l), e);
  }
  function Kc(e, t, n, r, l) {
    switch (t) {
      case "focusin":
        return Nn = Kr(Nn, e, t, n, r, l), !0;
      case "dragenter":
        return Cn = Kr(Cn, e, t, n, r, l), !0;
      case "mouseover":
        return En = Kr(En, e, t, n, r, l), !0;
      case "pointerover":
        var i = l.pointerId;
        return Vr.set(i, Kr(Vr.get(i) || null, e, t, n, r, l)), !0;
      case "gotpointercapture":
        return i = l.pointerId, Qr.set(i, Kr(Qr.get(i) || null, e, t, n, r, l)), !0;
    }
    return !1;
  }
  function Ho(e) {
    var t = Kn(e.target);
    if (t !== null) {
      var n = gt(t);
      if (n !== null) {
        if (t = n.tag, t === 13) {
          if (t = ar(n), t !== null) {
            e.blockedOn = t, Bo(e.priority, function() {
              $o(n);
            });
            return;
          }
        } else if (t === 3 && n.stateNode.current.memoizedState.isDehydrated) {
          e.blockedOn = n.tag === 3 ? n.stateNode.containerInfo : null;
          return;
        }
      }
    }
    e.blockedOn = null;
  }
  function zl(e) {
    if (e.blockedOn !== null) return !1;
    for (var t = e.targetContainers; 0 < t.length; ) {
      var n = Ki(e.domEventName, e.eventSystemFlags, t[0], e.nativeEvent);
      if (n === null) {
        n = e.nativeEvent;
        var r = new n.constructor(n.type, n);
        Jt = r, n.target.dispatchEvent(r), Jt = null;
      } else return t = sl(n), t !== null && Hi(t), e.blockedOn = n, !1;
      t.shift();
    }
    return !0;
  }
  function Vo(e, t, n) {
    zl(e) && n.delete(t);
  }
  function Yc() {
    Vi = !1, Nn !== null && zl(Nn) && (Nn = null), Cn !== null && zl(Cn) && (Cn = null), En !== null && zl(En) && (En = null), Vr.forEach(Vo), Qr.forEach(Vo);
  }
  function Yr(e, t) {
    e.blockedOn === t && (e.blockedOn = null, Vi || (Vi = !0, c.unstable_scheduleCallback(c.unstable_NormalPriority, Yc)));
  }
  function Xr(e) {
    function t(l) {
      return Yr(l, e);
    }
    if (0 < Tl.length) {
      Yr(Tl[0], e);
      for (var n = 1; n < Tl.length; n++) {
        var r = Tl[n];
        r.blockedOn === e && (r.blockedOn = null);
      }
    }
    for (Nn !== null && Yr(Nn, e), Cn !== null && Yr(Cn, e), En !== null && Yr(En, e), Vr.forEach(t), Qr.forEach(t), n = 0; n < _n.length; n++) r = _n[n], r.blockedOn === e && (r.blockedOn = null);
    for (; 0 < _n.length && (n = _n[0], n.blockedOn === null); ) Ho(n), n.blockedOn === null && _n.shift();
  }
  var cr = ne.ReactCurrentBatchConfig, Al = !0;
  function Xc(e, t, n, r) {
    var l = Te, i = cr.transition;
    cr.transition = null;
    try {
      Te = 1, Qi(e, t, n, r);
    } finally {
      Te = l, cr.transition = i;
    }
  }
  function Gc(e, t, n, r) {
    var l = Te, i = cr.transition;
    cr.transition = null;
    try {
      Te = 4, Qi(e, t, n, r);
    } finally {
      Te = l, cr.transition = i;
    }
  }
  function Qi(e, t, n, r) {
    if (Al) {
      var l = Ki(e, t, n, r);
      if (l === null) us(e, t, r, Ol, n), Wo(e, r);
      else if (Kc(l, e, t, n, r)) r.stopPropagation();
      else if (Wo(e, r), t & 4 && -1 < Qc.indexOf(e)) {
        for (; l !== null; ) {
          var i = sl(l);
          if (i !== null && Fo(i), i = Ki(e, t, n, r), i === null && us(e, t, r, Ol, n), i === l) break;
          l = i;
        }
        l !== null && r.stopPropagation();
      } else us(e, t, r, null, n);
    }
  }
  var Ol = null;
  function Ki(e, t, n, r) {
    if (Ol = null, e = Bt(r), e = Kn(e), e !== null) if (t = gt(e), t === null) e = null;
    else if (n = t.tag, n === 13) {
      if (e = ar(t), e !== null) return e;
      e = null;
    } else if (n === 3) {
      if (t.stateNode.current.memoizedState.isDehydrated) return t.tag === 3 ? t.stateNode.containerInfo : null;
      e = null;
    } else t !== e && (e = null);
    return Ol = e, null;
  }
  function Qo(e) {
    switch (e) {
      case "cancel":
      case "click":
      case "close":
      case "contextmenu":
      case "copy":
      case "cut":
      case "auxclick":
      case "dblclick":
      case "dragend":
      case "dragstart":
      case "drop":
      case "focusin":
      case "focusout":
      case "input":
      case "invalid":
      case "keydown":
      case "keypress":
      case "keyup":
      case "mousedown":
      case "mouseup":
      case "paste":
      case "pause":
      case "play":
      case "pointercancel":
      case "pointerdown":
      case "pointerup":
      case "ratechange":
      case "reset":
      case "resize":
      case "seeked":
      case "submit":
      case "touchcancel":
      case "touchend":
      case "touchstart":
      case "volumechange":
      case "change":
      case "selectionchange":
      case "textInput":
      case "compositionstart":
      case "compositionend":
      case "compositionupdate":
      case "beforeblur":
      case "afterblur":
      case "beforeinput":
      case "blur":
      case "fullscreenchange":
      case "focus":
      case "hashchange":
      case "popstate":
      case "select":
      case "selectstart":
        return 1;
      case "drag":
      case "dragenter":
      case "dragexit":
      case "dragleave":
      case "dragover":
      case "mousemove":
      case "mouseout":
      case "mouseover":
      case "pointermove":
      case "pointerout":
      case "pointerover":
      case "scroll":
      case "toggle":
      case "touchmove":
      case "wheel":
      case "mouseenter":
      case "mouseleave":
      case "pointerenter":
      case "pointerleave":
        return 4;
      case "message":
        switch (Dc()) {
          case $i:
            return 1;
          case Ao:
            return 4;
          case _l:
          case Ic:
            return 16;
          case Oo:
            return 536870912;
          default:
            return 16;
        }
      default:
        return 16;
    }
  }
  var Mn = null, Yi = null, Dl = null;
  function Ko() {
    if (Dl) return Dl;
    var e, t = Yi, n = t.length, r, l = "value" in Mn ? Mn.value : Mn.textContent, i = l.length;
    for (e = 0; e < n && t[e] === l[e]; e++) ;
    var a = n - e;
    for (r = 1; r <= a && t[n - r] === l[i - r]; r++) ;
    return Dl = l.slice(e, 1 < r ? 1 - r : void 0);
  }
  function Il(e) {
    var t = e.keyCode;
    return "charCode" in e ? (e = e.charCode, e === 0 && t === 13 && (e = 13)) : e = t, e === 10 && (e = 13), 32 <= e || e === 13 ? e : 0;
  }
  function Fl() {
    return !0;
  }
  function Yo() {
    return !1;
  }
  function Mt(e) {
    function t(n, r, l, i, a) {
      this._reactName = n, this._targetInst = l, this.type = r, this.nativeEvent = i, this.target = a, this.currentTarget = null;
      for (var f in e) e.hasOwnProperty(f) && (n = e[f], this[f] = n ? n(i) : i[f]);
      return this.isDefaultPrevented = (i.defaultPrevented != null ? i.defaultPrevented : i.returnValue === !1) ? Fl : Yo, this.isPropagationStopped = Yo, this;
    }
    return O(t.prototype, { preventDefault: function() {
      this.defaultPrevented = !0;
      var n = this.nativeEvent;
      n && (n.preventDefault ? n.preventDefault() : typeof n.returnValue != "unknown" && (n.returnValue = !1), this.isDefaultPrevented = Fl);
    }, stopPropagation: function() {
      var n = this.nativeEvent;
      n && (n.stopPropagation ? n.stopPropagation() : typeof n.cancelBubble != "unknown" && (n.cancelBubble = !0), this.isPropagationStopped = Fl);
    }, persist: function() {
    }, isPersistent: Fl }), t;
  }
  var dr = { eventPhase: 0, bubbles: 0, cancelable: 0, timeStamp: function(e) {
    return e.timeStamp || Date.now();
  }, defaultPrevented: 0, isTrusted: 0 }, Xi = Mt(dr), Gr = O({}, dr, { view: 0, detail: 0 }), Zc = Mt(Gr), Gi, Zi, Zr, $l = O({}, Gr, { screenX: 0, screenY: 0, clientX: 0, clientY: 0, pageX: 0, pageY: 0, ctrlKey: 0, shiftKey: 0, altKey: 0, metaKey: 0, getModifierState: Ji, button: 0, buttons: 0, relatedTarget: function(e) {
    return e.relatedTarget === void 0 ? e.fromElement === e.srcElement ? e.toElement : e.fromElement : e.relatedTarget;
  }, movementX: function(e) {
    return "movementX" in e ? e.movementX : (e !== Zr && (Zr && e.type === "mousemove" ? (Gi = e.screenX - Zr.screenX, Zi = e.screenY - Zr.screenY) : Zi = Gi = 0, Zr = e), Gi);
  }, movementY: function(e) {
    return "movementY" in e ? e.movementY : Zi;
  } }), Xo = Mt($l), qc = O({}, $l, { dataTransfer: 0 }), Jc = Mt(qc), bc = O({}, Gr, { relatedTarget: 0 }), qi = Mt(bc), ed = O({}, dr, { animationName: 0, elapsedTime: 0, pseudoElement: 0 }), td = Mt(ed), nd = O({}, dr, { clipboardData: function(e) {
    return "clipboardData" in e ? e.clipboardData : window.clipboardData;
  } }), rd = Mt(nd), ld = O({}, dr, { data: 0 }), Go = Mt(ld), id = {
    Esc: "Escape",
    Spacebar: " ",
    Left: "ArrowLeft",
    Up: "ArrowUp",
    Right: "ArrowRight",
    Down: "ArrowDown",
    Del: "Delete",
    Win: "OS",
    Menu: "ContextMenu",
    Apps: "ContextMenu",
    Scroll: "ScrollLock",
    MozPrintableKey: "Unidentified"
  }, sd = {
    8: "Backspace",
    9: "Tab",
    12: "Clear",
    13: "Enter",
    16: "Shift",
    17: "Control",
    18: "Alt",
    19: "Pause",
    20: "CapsLock",
    27: "Escape",
    32: " ",
    33: "PageUp",
    34: "PageDown",
    35: "End",
    36: "Home",
    37: "ArrowLeft",
    38: "ArrowUp",
    39: "ArrowRight",
    40: "ArrowDown",
    45: "Insert",
    46: "Delete",
    112: "F1",
    113: "F2",
    114: "F3",
    115: "F4",
    116: "F5",
    117: "F6",
    118: "F7",
    119: "F8",
    120: "F9",
    121: "F10",
    122: "F11",
    123: "F12",
    144: "NumLock",
    145: "ScrollLock",
    224: "Meta"
  }, od = { Alt: "altKey", Control: "ctrlKey", Meta: "metaKey", Shift: "shiftKey" };
  function ad(e) {
    var t = this.nativeEvent;
    return t.getModifierState ? t.getModifierState(e) : (e = od[e]) ? !!t[e] : !1;
  }
  function Ji() {
    return ad;
  }
  var ud = O({}, Gr, { key: function(e) {
    if (e.key) {
      var t = id[e.key] || e.key;
      if (t !== "Unidentified") return t;
    }
    return e.type === "keypress" ? (e = Il(e), e === 13 ? "Enter" : String.fromCharCode(e)) : e.type === "keydown" || e.type === "keyup" ? sd[e.keyCode] || "Unidentified" : "";
  }, code: 0, location: 0, ctrlKey: 0, shiftKey: 0, altKey: 0, metaKey: 0, repeat: 0, locale: 0, getModifierState: Ji, charCode: function(e) {
    return e.type === "keypress" ? Il(e) : 0;
  }, keyCode: function(e) {
    return e.type === "keydown" || e.type === "keyup" ? e.keyCode : 0;
  }, which: function(e) {
    return e.type === "keypress" ? Il(e) : e.type === "keydown" || e.type === "keyup" ? e.keyCode : 0;
  } }), cd = Mt(ud), dd = O({}, $l, { pointerId: 0, width: 0, height: 0, pressure: 0, tangentialPressure: 0, tiltX: 0, tiltY: 0, twist: 0, pointerType: 0, isPrimary: 0 }), Zo = Mt(dd), fd = O({}, Gr, { touches: 0, targetTouches: 0, changedTouches: 0, altKey: 0, metaKey: 0, ctrlKey: 0, shiftKey: 0, getModifierState: Ji }), pd = Mt(fd), hd = O({}, dr, { propertyName: 0, elapsedTime: 0, pseudoElement: 0 }), md = Mt(hd), vd = O({}, $l, {
    deltaX: function(e) {
      return "deltaX" in e ? e.deltaX : "wheelDeltaX" in e ? -e.wheelDeltaX : 0;
    },
    deltaY: function(e) {
      return "deltaY" in e ? e.deltaY : "wheelDeltaY" in e ? -e.wheelDeltaY : "wheelDelta" in e ? -e.wheelDelta : 0;
    },
    deltaZ: 0,
    deltaMode: 0
  }), yd = Mt(vd), gd = [9, 13, 27, 32], bi = H && "CompositionEvent" in window, qr = null;
  H && "documentMode" in document && (qr = document.documentMode);
  var wd = H && "TextEvent" in window && !qr, qo = H && (!bi || qr && 8 < qr && 11 >= qr), Jo = " ", bo = !1;
  function ea(e, t) {
    switch (e) {
      case "keyup":
        return gd.indexOf(t.keyCode) !== -1;
      case "keydown":
        return t.keyCode !== 229;
      case "keypress":
      case "mousedown":
      case "focusout":
        return !0;
      default:
        return !1;
    }
  }
  function ta(e) {
    return e = e.detail, typeof e == "object" && "data" in e ? e.data : null;
  }
  var fr = !1;
  function xd(e, t) {
    switch (e) {
      case "compositionend":
        return ta(t);
      case "keypress":
        return t.which !== 32 ? null : (bo = !0, Jo);
      case "textInput":
        return e = t.data, e === Jo && bo ? null : e;
      default:
        return null;
    }
  }
  function kd(e, t) {
    if (fr) return e === "compositionend" || !bi && ea(e, t) ? (e = Ko(), Dl = Yi = Mn = null, fr = !1, e) : null;
    switch (e) {
      case "paste":
        return null;
      case "keypress":
        if (!(t.ctrlKey || t.altKey || t.metaKey) || t.ctrlKey && t.altKey) {
          if (t.char && 1 < t.char.length) return t.char;
          if (t.which) return String.fromCharCode(t.which);
        }
        return null;
      case "compositionend":
        return qo && t.locale !== "ko" ? null : t.data;
      default:
        return null;
    }
  }
  var Sd = { color: !0, date: !0, datetime: !0, "datetime-local": !0, email: !0, month: !0, number: !0, password: !0, range: !0, search: !0, tel: !0, text: !0, time: !0, url: !0, week: !0 };
  function na(e) {
    var t = e && e.nodeName && e.nodeName.toLowerCase();
    return t === "input" ? !!Sd[e.type] : t === "textarea";
  }
  function ra(e, t, n, r) {
    Fr(r), t = Vl(t, "onChange"), 0 < t.length && (n = new Xi("onChange", "change", null, n, r), e.push({ event: n, listeners: t }));
  }
  var Jr = null, br = null;
  function jd(e) {
    ka(e, 0);
  }
  function Ul(e) {
    var t = yr(e);
    if (xe(t)) return e;
  }
  function Nd(e, t) {
    if (e === "change") return t;
  }
  var la = !1;
  if (H) {
    var es;
    if (H) {
      var ts = "oninput" in document;
      if (!ts) {
        var ia = document.createElement("div");
        ia.setAttribute("oninput", "return;"), ts = typeof ia.oninput == "function";
      }
      es = ts;
    } else es = !1;
    la = es && (!document.documentMode || 9 < document.documentMode);
  }
  function sa() {
    Jr && (Jr.detachEvent("onpropertychange", oa), br = Jr = null);
  }
  function oa(e) {
    if (e.propertyName === "value" && Ul(br)) {
      var t = [];
      ra(t, br, e, Bt(e)), fe(jd, t);
    }
  }
  function Cd(e, t, n) {
    e === "focusin" ? (sa(), Jr = t, br = n, Jr.attachEvent("onpropertychange", oa)) : e === "focusout" && sa();
  }
  function Ed(e) {
    if (e === "selectionchange" || e === "keyup" || e === "keydown") return Ul(br);
  }
  function _d(e, t) {
    if (e === "click") return Ul(t);
  }
  function Md(e, t) {
    if (e === "input" || e === "change") return Ul(t);
  }
  function Rd(e, t) {
    return e === t && (e !== 0 || 1 / e === 1 / t) || e !== e && t !== t;
  }
  var Vt = typeof Object.is == "function" ? Object.is : Rd;
  function el(e, t) {
    if (Vt(e, t)) return !0;
    if (typeof e != "object" || e === null || typeof t != "object" || t === null) return !1;
    var n = Object.keys(e), r = Object.keys(t);
    if (n.length !== r.length) return !1;
    for (r = 0; r < n.length; r++) {
      var l = n[r];
      if (!A.call(t, l) || !Vt(e[l], t[l])) return !1;
    }
    return !0;
  }
  function aa(e) {
    for (; e && e.firstChild; ) e = e.firstChild;
    return e;
  }
  function ua(e, t) {
    var n = aa(e);
    e = 0;
    for (var r; n; ) {
      if (n.nodeType === 3) {
        if (r = e + n.textContent.length, e <= t && r >= t) return { node: n, offset: t - e };
        e = r;
      }
      e: {
        for (; n; ) {
          if (n.nextSibling) {
            n = n.nextSibling;
            break e;
          }
          n = n.parentNode;
        }
        n = void 0;
      }
      n = aa(n);
    }
  }
  function ca(e, t) {
    return e && t ? e === t ? !0 : e && e.nodeType === 3 ? !1 : t && t.nodeType === 3 ? ca(e, t.parentNode) : "contains" in e ? e.contains(t) : e.compareDocumentPosition ? !!(e.compareDocumentPosition(t) & 16) : !1 : !1;
  }
  function da() {
    for (var e = window, t = ze(); t instanceof e.HTMLIFrameElement; ) {
      try {
        var n = typeof t.contentWindow.location.href == "string";
      } catch {
        n = !1;
      }
      if (n) e = t.contentWindow;
      else break;
      t = ze(e.document);
    }
    return t;
  }
  function ns(e) {
    var t = e && e.nodeName && e.nodeName.toLowerCase();
    return t && (t === "input" && (e.type === "text" || e.type === "search" || e.type === "tel" || e.type === "url" || e.type === "password") || t === "textarea" || e.contentEditable === "true");
  }
  function Pd(e) {
    var t = da(), n = e.focusedElem, r = e.selectionRange;
    if (t !== n && n && n.ownerDocument && ca(n.ownerDocument.documentElement, n)) {
      if (r !== null && ns(n)) {
        if (t = r.start, e = r.end, e === void 0 && (e = t), "selectionStart" in n) n.selectionStart = t, n.selectionEnd = Math.min(e, n.value.length);
        else if (e = (t = n.ownerDocument || document) && t.defaultView || window, e.getSelection) {
          e = e.getSelection();
          var l = n.textContent.length, i = Math.min(r.start, l);
          r = r.end === void 0 ? i : Math.min(r.end, l), !e.extend && i > r && (l = r, r = i, i = l), l = ua(n, i);
          var a = ua(
            n,
            r
          );
          l && a && (e.rangeCount !== 1 || e.anchorNode !== l.node || e.anchorOffset !== l.offset || e.focusNode !== a.node || e.focusOffset !== a.offset) && (t = t.createRange(), t.setStart(l.node, l.offset), e.removeAllRanges(), i > r ? (e.addRange(t), e.extend(a.node, a.offset)) : (t.setEnd(a.node, a.offset), e.addRange(t)));
        }
      }
      for (t = [], e = n; e = e.parentNode; ) e.nodeType === 1 && t.push({ element: e, left: e.scrollLeft, top: e.scrollTop });
      for (typeof n.focus == "function" && n.focus(), n = 0; n < t.length; n++) e = t[n], e.element.scrollLeft = e.left, e.element.scrollTop = e.top;
    }
  }
  var Ld = H && "documentMode" in document && 11 >= document.documentMode, pr = null, rs = null, tl = null, ls = !1;
  function fa(e, t, n) {
    var r = n.window === n ? n.document : n.nodeType === 9 ? n : n.ownerDocument;
    ls || pr == null || pr !== ze(r) || (r = pr, "selectionStart" in r && ns(r) ? r = { start: r.selectionStart, end: r.selectionEnd } : (r = (r.ownerDocument && r.ownerDocument.defaultView || window).getSelection(), r = { anchorNode: r.anchorNode, anchorOffset: r.anchorOffset, focusNode: r.focusNode, focusOffset: r.focusOffset }), tl && el(tl, r) || (tl = r, r = Vl(rs, "onSelect"), 0 < r.length && (t = new Xi("onSelect", "select", null, t, n), e.push({ event: t, listeners: r }), t.target = pr)));
  }
  function Bl(e, t) {
    var n = {};
    return n[e.toLowerCase()] = t.toLowerCase(), n["Webkit" + e] = "webkit" + t, n["Moz" + e] = "moz" + t, n;
  }
  var hr = { animationend: Bl("Animation", "AnimationEnd"), animationiteration: Bl("Animation", "AnimationIteration"), animationstart: Bl("Animation", "AnimationStart"), transitionend: Bl("Transition", "TransitionEnd") }, is = {}, pa = {};
  H && (pa = document.createElement("div").style, "AnimationEvent" in window || (delete hr.animationend.animation, delete hr.animationiteration.animation, delete hr.animationstart.animation), "TransitionEvent" in window || delete hr.transitionend.transition);
  function Wl(e) {
    if (is[e]) return is[e];
    if (!hr[e]) return e;
    var t = hr[e], n;
    for (n in t) if (t.hasOwnProperty(n) && n in pa) return is[e] = t[n];
    return e;
  }
  var ha = Wl("animationend"), ma = Wl("animationiteration"), va = Wl("animationstart"), ya = Wl("transitionend"), ga = /* @__PURE__ */ new Map(), wa = "abort auxClick cancel canPlay canPlayThrough click close contextMenu copy cut drag dragEnd dragEnter dragExit dragLeave dragOver dragStart drop durationChange emptied encrypted ended error gotPointerCapture input invalid keyDown keyPress keyUp load loadedData loadedMetadata loadStart lostPointerCapture mouseDown mouseMove mouseOut mouseOver mouseUp paste pause play playing pointerCancel pointerDown pointerMove pointerOut pointerOver pointerUp progress rateChange reset resize seeked seeking stalled submit suspend timeUpdate touchCancel touchEnd touchStart volumeChange scroll toggle touchMove waiting wheel".split(" ");
  function Rn(e, t) {
    ga.set(e, t), w(t, [e]);
  }
  for (var ss = 0; ss < wa.length; ss++) {
    var os = wa[ss], Td = os.toLowerCase(), zd = os[0].toUpperCase() + os.slice(1);
    Rn(Td, "on" + zd);
  }
  Rn(ha, "onAnimationEnd"), Rn(ma, "onAnimationIteration"), Rn(va, "onAnimationStart"), Rn("dblclick", "onDoubleClick"), Rn("focusin", "onFocus"), Rn("focusout", "onBlur"), Rn(ya, "onTransitionEnd"), T("onMouseEnter", ["mouseout", "mouseover"]), T("onMouseLeave", ["mouseout", "mouseover"]), T("onPointerEnter", ["pointerout", "pointerover"]), T("onPointerLeave", ["pointerout", "pointerover"]), w("onChange", "change click focusin focusout input keydown keyup selectionchange".split(" ")), w("onSelect", "focusout contextmenu dragend focusin keydown keyup mousedown mouseup selectionchange".split(" ")), w("onBeforeInput", ["compositionend", "keypress", "textInput", "paste"]), w("onCompositionEnd", "compositionend focusout keydown keypress keyup mousedown".split(" ")), w("onCompositionStart", "compositionstart focusout keydown keypress keyup mousedown".split(" ")), w("onCompositionUpdate", "compositionupdate focusout keydown keypress keyup mousedown".split(" "));
  var nl = "abort canplay canplaythrough durationchange emptied encrypted ended error loadeddata loadedmetadata loadstart pause play playing progress ratechange resize seeked seeking stalled suspend timeupdate volumechange waiting".split(" "), Ad = new Set("cancel close invalid load scroll toggle".split(" ").concat(nl));
  function xa(e, t, n) {
    var r = e.type || "unknown-event";
    e.currentTarget = n, or(r, t, void 0, e), e.currentTarget = null;
  }
  function ka(e, t) {
    t = (t & 4) !== 0;
    for (var n = 0; n < e.length; n++) {
      var r = e[n], l = r.event;
      r = r.listeners;
      e: {
        var i = void 0;
        if (t) for (var a = r.length - 1; 0 <= a; a--) {
          var f = r[a], p = f.instance, k = f.currentTarget;
          if (f = f.listener, p !== i && l.isPropagationStopped()) break e;
          xa(l, f, k), i = p;
        }
        else for (a = 0; a < r.length; a++) {
          if (f = r[a], p = f.instance, k = f.currentTarget, f = f.listener, p !== i && l.isPropagationStopped()) break e;
          xa(l, f, k), i = p;
        }
      }
    }
    if (Je) throw e = bt, Je = !1, bt = null, e;
  }
  function Fe(e, t) {
    var n = t[ms];
    n === void 0 && (n = t[ms] = /* @__PURE__ */ new Set());
    var r = e + "__bubble";
    n.has(r) || (Sa(t, e, 2, !1), n.add(r));
  }
  function as(e, t, n) {
    var r = 0;
    t && (r |= 4), Sa(n, e, r, t);
  }
  var Hl = "_reactListening" + Math.random().toString(36).slice(2);
  function rl(e) {
    if (!e[Hl]) {
      e[Hl] = !0, x.forEach(function(n) {
        n !== "selectionchange" && (Ad.has(n) || as(n, !1, e), as(n, !0, e));
      });
      var t = e.nodeType === 9 ? e : e.ownerDocument;
      t === null || t[Hl] || (t[Hl] = !0, as("selectionchange", !1, t));
    }
  }
  function Sa(e, t, n, r) {
    switch (Qo(t)) {
      case 1:
        var l = Xc;
        break;
      case 4:
        l = Gc;
        break;
      default:
        l = Qi;
    }
    n = l.bind(null, t, n, e), l = void 0, !Ae || t !== "touchstart" && t !== "touchmove" && t !== "wheel" || (l = !0), r ? l !== void 0 ? e.addEventListener(t, n, { capture: !0, passive: l }) : e.addEventListener(t, n, !0) : l !== void 0 ? e.addEventListener(t, n, { passive: l }) : e.addEventListener(t, n, !1);
  }
  function us(e, t, n, r, l) {
    var i = r;
    if ((t & 1) === 0 && (t & 2) === 0 && r !== null) e: for (; ; ) {
      if (r === null) return;
      var a = r.tag;
      if (a === 3 || a === 4) {
        var f = r.stateNode.containerInfo;
        if (f === l || f.nodeType === 8 && f.parentNode === l) break;
        if (a === 4) for (a = r.return; a !== null; ) {
          var p = a.tag;
          if ((p === 3 || p === 4) && (p = a.stateNode.containerInfo, p === l || p.nodeType === 8 && p.parentNode === l)) return;
          a = a.return;
        }
        for (; f !== null; ) {
          if (a = Kn(f), a === null) return;
          if (p = a.tag, p === 5 || p === 6) {
            r = i = a;
            continue e;
          }
          f = f.parentNode;
        }
      }
      r = r.return;
    }
    fe(function() {
      var k = i, _ = Bt(n), M = [];
      e: {
        var E = ga.get(e);
        if (E !== void 0) {
          var $ = Xi, K = e;
          switch (e) {
            case "keypress":
              if (Il(n) === 0) break e;
            case "keydown":
            case "keyup":
              $ = cd;
              break;
            case "focusin":
              K = "focus", $ = qi;
              break;
            case "focusout":
              K = "blur", $ = qi;
              break;
            case "beforeblur":
            case "afterblur":
              $ = qi;
              break;
            case "click":
              if (n.button === 2) break e;
            case "auxclick":
            case "dblclick":
            case "mousedown":
            case "mousemove":
            case "mouseup":
            case "mouseout":
            case "mouseover":
            case "contextmenu":
              $ = Xo;
              break;
            case "drag":
            case "dragend":
            case "dragenter":
            case "dragexit":
            case "dragleave":
            case "dragover":
            case "dragstart":
            case "drop":
              $ = Jc;
              break;
            case "touchcancel":
            case "touchend":
            case "touchmove":
            case "touchstart":
              $ = pd;
              break;
            case ha:
            case ma:
            case va:
              $ = td;
              break;
            case ya:
              $ = md;
              break;
            case "scroll":
              $ = Zc;
              break;
            case "wheel":
              $ = yd;
              break;
            case "copy":
            case "cut":
            case "paste":
              $ = rd;
              break;
            case "gotpointercapture":
            case "lostpointercapture":
            case "pointercancel":
            case "pointerdown":
            case "pointermove":
            case "pointerout":
            case "pointerover":
            case "pointerup":
              $ = Zo;
          }
          var X = (t & 4) !== 0, Ye = !X && e === "scroll", v = X ? E !== null ? E + "Capture" : null : E;
          X = [];
          for (var m = k, g; m !== null; ) {
            g = m;
            var L = g.stateNode;
            if (g.tag === 5 && L !== null && (g = L, v !== null && (L = Ue(m, v), L != null && X.push(ll(m, L, g)))), Ye) break;
            m = m.return;
          }
          0 < X.length && (E = new $(E, K, null, n, _), M.push({ event: E, listeners: X }));
        }
      }
      if ((t & 7) === 0) {
        e: {
          if (E = e === "mouseover" || e === "pointerover", $ = e === "mouseout" || e === "pointerout", E && n !== Jt && (K = n.relatedTarget || n.fromElement) && (Kn(K) || K[pn])) break e;
          if (($ || E) && (E = _.window === _ ? _ : (E = _.ownerDocument) ? E.defaultView || E.parentWindow : window, $ ? (K = n.relatedTarget || n.toElement, $ = k, K = K ? Kn(K) : null, K !== null && (Ye = gt(K), K !== Ye || K.tag !== 5 && K.tag !== 6) && (K = null)) : ($ = null, K = k), $ !== K)) {
            if (X = Xo, L = "onMouseLeave", v = "onMouseEnter", m = "mouse", (e === "pointerout" || e === "pointerover") && (X = Zo, L = "onPointerLeave", v = "onPointerEnter", m = "pointer"), Ye = $ == null ? E : yr($), g = K == null ? E : yr(K), E = new X(L, m + "leave", $, n, _), E.target = Ye, E.relatedTarget = g, L = null, Kn(_) === k && (X = new X(v, m + "enter", K, n, _), X.target = g, X.relatedTarget = Ye, L = X), Ye = L, $ && K) t: {
              for (X = $, v = K, m = 0, g = X; g; g = mr(g)) m++;
              for (g = 0, L = v; L; L = mr(L)) g++;
              for (; 0 < m - g; ) X = mr(X), m--;
              for (; 0 < g - m; ) v = mr(v), g--;
              for (; m--; ) {
                if (X === v || v !== null && X === v.alternate) break t;
                X = mr(X), v = mr(v);
              }
              X = null;
            }
            else X = null;
            $ !== null && ja(M, E, $, X, !1), K !== null && Ye !== null && ja(M, Ye, K, X, !0);
          }
        }
        e: {
          if (E = k ? yr(k) : window, $ = E.nodeName && E.nodeName.toLowerCase(), $ === "select" || $ === "input" && E.type === "file") var q = Nd;
          else if (na(E)) if (la) q = Md;
          else {
            q = Ed;
            var ie = Cd;
          }
          else ($ = E.nodeName) && $.toLowerCase() === "input" && (E.type === "checkbox" || E.type === "radio") && (q = _d);
          if (q && (q = q(e, k))) {
            ra(M, q, n, _);
            break e;
          }
          ie && ie(e, E, k), e === "focusout" && (ie = E._wrapperState) && ie.controlled && E.type === "number" && De(E, "number", E.value);
        }
        switch (ie = k ? yr(k) : window, e) {
          case "focusin":
            (na(ie) || ie.contentEditable === "true") && (pr = ie, rs = k, tl = null);
            break;
          case "focusout":
            tl = rs = pr = null;
            break;
          case "mousedown":
            ls = !0;
            break;
          case "contextmenu":
          case "mouseup":
          case "dragend":
            ls = !1, fa(M, n, _);
            break;
          case "selectionchange":
            if (Ld) break;
          case "keydown":
          case "keyup":
            fa(M, n, _);
        }
        var se;
        if (bi) e: {
          switch (e) {
            case "compositionstart":
              var ce = "onCompositionStart";
              break e;
            case "compositionend":
              ce = "onCompositionEnd";
              break e;
            case "compositionupdate":
              ce = "onCompositionUpdate";
              break e;
          }
          ce = void 0;
        }
        else fr ? ea(e, n) && (ce = "onCompositionEnd") : e === "keydown" && n.keyCode === 229 && (ce = "onCompositionStart");
        ce && (qo && n.locale !== "ko" && (fr || ce !== "onCompositionStart" ? ce === "onCompositionEnd" && fr && (se = Ko()) : (Mn = _, Yi = "value" in Mn ? Mn.value : Mn.textContent, fr = !0)), ie = Vl(k, ce), 0 < ie.length && (ce = new Go(ce, e, null, n, _), M.push({ event: ce, listeners: ie }), se ? ce.data = se : (se = ta(n), se !== null && (ce.data = se)))), (se = wd ? xd(e, n) : kd(e, n)) && (k = Vl(k, "onBeforeInput"), 0 < k.length && (_ = new Go("onBeforeInput", "beforeinput", null, n, _), M.push({ event: _, listeners: k }), _.data = se));
      }
      ka(M, t);
    });
  }
  function ll(e, t, n) {
    return { instance: e, listener: t, currentTarget: n };
  }
  function Vl(e, t) {
    for (var n = t + "Capture", r = []; e !== null; ) {
      var l = e, i = l.stateNode;
      l.tag === 5 && i !== null && (l = i, i = Ue(e, n), i != null && r.unshift(ll(e, i, l)), i = Ue(e, t), i != null && r.push(ll(e, i, l))), e = e.return;
    }
    return r;
  }
  function mr(e) {
    if (e === null) return null;
    do
      e = e.return;
    while (e && e.tag !== 5);
    return e || null;
  }
  function ja(e, t, n, r, l) {
    for (var i = t._reactName, a = []; n !== null && n !== r; ) {
      var f = n, p = f.alternate, k = f.stateNode;
      if (p !== null && p === r) break;
      f.tag === 5 && k !== null && (f = k, l ? (p = Ue(n, i), p != null && a.unshift(ll(n, p, f))) : l || (p = Ue(n, i), p != null && a.push(ll(n, p, f)))), n = n.return;
    }
    a.length !== 0 && e.push({ event: t, listeners: a });
  }
  var Od = /\r\n?/g, Dd = /\u0000|\uFFFD/g;
  function Na(e) {
    return (typeof e == "string" ? e : "" + e).replace(Od, `
`).replace(Dd, "");
  }
  function Ql(e, t, n) {
    if (t = Na(t), Na(e) !== t && n) throw Error(u(425));
  }
  function Kl() {
  }
  var cs = null, ds = null;
  function fs(e, t) {
    return e === "textarea" || e === "noscript" || typeof t.children == "string" || typeof t.children == "number" || typeof t.dangerouslySetInnerHTML == "object" && t.dangerouslySetInnerHTML !== null && t.dangerouslySetInnerHTML.__html != null;
  }
  var ps = typeof setTimeout == "function" ? setTimeout : void 0, Id = typeof clearTimeout == "function" ? clearTimeout : void 0, Ca = typeof Promise == "function" ? Promise : void 0, Fd = typeof queueMicrotask == "function" ? queueMicrotask : typeof Ca < "u" ? function(e) {
    return Ca.resolve(null).then(e).catch($d);
  } : ps;
  function $d(e) {
    setTimeout(function() {
      throw e;
    });
  }
  function hs(e, t) {
    var n = t, r = 0;
    do {
      var l = n.nextSibling;
      if (e.removeChild(n), l && l.nodeType === 8) if (n = l.data, n === "/$") {
        if (r === 0) {
          e.removeChild(l), Xr(t);
          return;
        }
        r--;
      } else n !== "$" && n !== "$?" && n !== "$!" || r++;
      n = l;
    } while (n);
    Xr(t);
  }
  function Pn(e) {
    for (; e != null; e = e.nextSibling) {
      var t = e.nodeType;
      if (t === 1 || t === 3) break;
      if (t === 8) {
        if (t = e.data, t === "$" || t === "$!" || t === "$?") break;
        if (t === "/$") return null;
      }
    }
    return e;
  }
  function Ea(e) {
    e = e.previousSibling;
    for (var t = 0; e; ) {
      if (e.nodeType === 8) {
        var n = e.data;
        if (n === "$" || n === "$!" || n === "$?") {
          if (t === 0) return e;
          t--;
        } else n === "/$" && t++;
      }
      e = e.previousSibling;
    }
    return null;
  }
  var vr = Math.random().toString(36).slice(2), tn = "__reactFiber$" + vr, il = "__reactProps$" + vr, pn = "__reactContainer$" + vr, ms = "__reactEvents$" + vr, Ud = "__reactListeners$" + vr, Bd = "__reactHandles$" + vr;
  function Kn(e) {
    var t = e[tn];
    if (t) return t;
    for (var n = e.parentNode; n; ) {
      if (t = n[pn] || n[tn]) {
        if (n = t.alternate, t.child !== null || n !== null && n.child !== null) for (e = Ea(e); e !== null; ) {
          if (n = e[tn]) return n;
          e = Ea(e);
        }
        return t;
      }
      e = n, n = e.parentNode;
    }
    return null;
  }
  function sl(e) {
    return e = e[tn] || e[pn], !e || e.tag !== 5 && e.tag !== 6 && e.tag !== 13 && e.tag !== 3 ? null : e;
  }
  function yr(e) {
    if (e.tag === 5 || e.tag === 6) return e.stateNode;
    throw Error(u(33));
  }
  function Yl(e) {
    return e[il] || null;
  }
  var vs = [], gr = -1;
  function Ln(e) {
    return { current: e };
  }
  function $e(e) {
    0 > gr || (e.current = vs[gr], vs[gr] = null, gr--);
  }
  function Ie(e, t) {
    gr++, vs[gr] = e.current, e.current = t;
  }
  var Tn = {}, at = Ln(Tn), xt = Ln(!1), Yn = Tn;
  function wr(e, t) {
    var n = e.type.contextTypes;
    if (!n) return Tn;
    var r = e.stateNode;
    if (r && r.__reactInternalMemoizedUnmaskedChildContext === t) return r.__reactInternalMemoizedMaskedChildContext;
    var l = {}, i;
    for (i in n) l[i] = t[i];
    return r && (e = e.stateNode, e.__reactInternalMemoizedUnmaskedChildContext = t, e.__reactInternalMemoizedMaskedChildContext = l), l;
  }
  function kt(e) {
    return e = e.childContextTypes, e != null;
  }
  function Xl() {
    $e(xt), $e(at);
  }
  function _a(e, t, n) {
    if (at.current !== Tn) throw Error(u(168));
    Ie(at, t), Ie(xt, n);
  }
  function Ma(e, t, n) {
    var r = e.stateNode;
    if (t = t.childContextTypes, typeof r.getChildContext != "function") return n;
    r = r.getChildContext();
    for (var l in r) if (!(l in t)) throw Error(u(108, b(e) || "Unknown", l));
    return O({}, n, r);
  }
  function Gl(e) {
    return e = (e = e.stateNode) && e.__reactInternalMemoizedMergedChildContext || Tn, Yn = at.current, Ie(at, e), Ie(xt, xt.current), !0;
  }
  function Ra(e, t, n) {
    var r = e.stateNode;
    if (!r) throw Error(u(169));
    n ? (e = Ma(e, t, Yn), r.__reactInternalMemoizedMergedChildContext = e, $e(xt), $e(at), Ie(at, e)) : $e(xt), Ie(xt, n);
  }
  var hn = null, Zl = !1, ys = !1;
  function Pa(e) {
    hn === null ? hn = [e] : hn.push(e);
  }
  function Wd(e) {
    Zl = !0, Pa(e);
  }
  function zn() {
    if (!ys && hn !== null) {
      ys = !0;
      var e = 0, t = Te;
      try {
        var n = hn;
        for (Te = 1; e < n.length; e++) {
          var r = n[e];
          do
            r = r(!0);
          while (r !== null);
        }
        hn = null, Zl = !1;
      } catch (l) {
        throw hn !== null && (hn = hn.slice(e + 1)), Br($i, zn), l;
      } finally {
        Te = t, ys = !1;
      }
    }
    return null;
  }
  var xr = [], kr = 0, ql = null, Jl = 0, Tt = [], zt = 0, Xn = null, mn = 1, vn = "";
  function Gn(e, t) {
    xr[kr++] = Jl, xr[kr++] = ql, ql = e, Jl = t;
  }
  function La(e, t, n) {
    Tt[zt++] = mn, Tt[zt++] = vn, Tt[zt++] = Xn, Xn = e;
    var r = mn;
    e = vn;
    var l = 32 - Ht(r) - 1;
    r &= ~(1 << l), n += 1;
    var i = 32 - Ht(t) + l;
    if (30 < i) {
      var a = l - l % 5;
      i = (r & (1 << a) - 1).toString(32), r >>= a, l -= a, mn = 1 << 32 - Ht(t) + l | n << l | r, vn = i + e;
    } else mn = 1 << i | n << l | r, vn = e;
  }
  function gs(e) {
    e.return !== null && (Gn(e, 1), La(e, 1, 0));
  }
  function ws(e) {
    for (; e === ql; ) ql = xr[--kr], xr[kr] = null, Jl = xr[--kr], xr[kr] = null;
    for (; e === Xn; ) Xn = Tt[--zt], Tt[zt] = null, vn = Tt[--zt], Tt[zt] = null, mn = Tt[--zt], Tt[zt] = null;
  }
  var Rt = null, Pt = null, Be = !1, Qt = null;
  function Ta(e, t) {
    var n = It(5, null, null, 0);
    n.elementType = "DELETED", n.stateNode = t, n.return = e, t = e.deletions, t === null ? (e.deletions = [n], e.flags |= 16) : t.push(n);
  }
  function za(e, t) {
    switch (e.tag) {
      case 5:
        var n = e.type;
        return t = t.nodeType !== 1 || n.toLowerCase() !== t.nodeName.toLowerCase() ? null : t, t !== null ? (e.stateNode = t, Rt = e, Pt = Pn(t.firstChild), !0) : !1;
      case 6:
        return t = e.pendingProps === "" || t.nodeType !== 3 ? null : t, t !== null ? (e.stateNode = t, Rt = e, Pt = null, !0) : !1;
      case 13:
        return t = t.nodeType !== 8 ? null : t, t !== null ? (n = Xn !== null ? { id: mn, overflow: vn } : null, e.memoizedState = { dehydrated: t, treeContext: n, retryLane: 1073741824 }, n = It(18, null, null, 0), n.stateNode = t, n.return = e, e.child = n, Rt = e, Pt = null, !0) : !1;
      default:
        return !1;
    }
  }
  function xs(e) {
    return (e.mode & 1) !== 0 && (e.flags & 128) === 0;
  }
  function ks(e) {
    if (Be) {
      var t = Pt;
      if (t) {
        var n = t;
        if (!za(e, t)) {
          if (xs(e)) throw Error(u(418));
          t = Pn(n.nextSibling);
          var r = Rt;
          t && za(e, t) ? Ta(r, n) : (e.flags = e.flags & -4097 | 2, Be = !1, Rt = e);
        }
      } else {
        if (xs(e)) throw Error(u(418));
        e.flags = e.flags & -4097 | 2, Be = !1, Rt = e;
      }
    }
  }
  function Aa(e) {
    for (e = e.return; e !== null && e.tag !== 5 && e.tag !== 3 && e.tag !== 13; ) e = e.return;
    Rt = e;
  }
  function bl(e) {
    if (e !== Rt) return !1;
    if (!Be) return Aa(e), Be = !0, !1;
    var t;
    if ((t = e.tag !== 3) && !(t = e.tag !== 5) && (t = e.type, t = t !== "head" && t !== "body" && !fs(e.type, e.memoizedProps)), t && (t = Pt)) {
      if (xs(e)) throw Oa(), Error(u(418));
      for (; t; ) Ta(e, t), t = Pn(t.nextSibling);
    }
    if (Aa(e), e.tag === 13) {
      if (e = e.memoizedState, e = e !== null ? e.dehydrated : null, !e) throw Error(u(317));
      e: {
        for (e = e.nextSibling, t = 0; e; ) {
          if (e.nodeType === 8) {
            var n = e.data;
            if (n === "/$") {
              if (t === 0) {
                Pt = Pn(e.nextSibling);
                break e;
              }
              t--;
            } else n !== "$" && n !== "$!" && n !== "$?" || t++;
          }
          e = e.nextSibling;
        }
        Pt = null;
      }
    } else Pt = Rt ? Pn(e.stateNode.nextSibling) : null;
    return !0;
  }
  function Oa() {
    for (var e = Pt; e; ) e = Pn(e.nextSibling);
  }
  function Sr() {
    Pt = Rt = null, Be = !1;
  }
  function Ss(e) {
    Qt === null ? Qt = [e] : Qt.push(e);
  }
  var Hd = ne.ReactCurrentBatchConfig;
  function ol(e, t, n) {
    if (e = n.ref, e !== null && typeof e != "function" && typeof e != "object") {
      if (n._owner) {
        if (n = n._owner, n) {
          if (n.tag !== 1) throw Error(u(309));
          var r = n.stateNode;
        }
        if (!r) throw Error(u(147, e));
        var l = r, i = "" + e;
        return t !== null && t.ref !== null && typeof t.ref == "function" && t.ref._stringRef === i ? t.ref : (t = function(a) {
          var f = l.refs;
          a === null ? delete f[i] : f[i] = a;
        }, t._stringRef = i, t);
      }
      if (typeof e != "string") throw Error(u(284));
      if (!n._owner) throw Error(u(290, e));
    }
    return e;
  }
  function ei(e, t) {
    throw e = Object.prototype.toString.call(t), Error(u(31, e === "[object Object]" ? "object with keys {" + Object.keys(t).join(", ") + "}" : e));
  }
  function Da(e) {
    var t = e._init;
    return t(e._payload);
  }
  function Ia(e) {
    function t(v, m) {
      if (e) {
        var g = v.deletions;
        g === null ? (v.deletions = [m], v.flags |= 16) : g.push(m);
      }
    }
    function n(v, m) {
      if (!e) return null;
      for (; m !== null; ) t(v, m), m = m.sibling;
      return null;
    }
    function r(v, m) {
      for (v = /* @__PURE__ */ new Map(); m !== null; ) m.key !== null ? v.set(m.key, m) : v.set(m.index, m), m = m.sibling;
      return v;
    }
    function l(v, m) {
      return v = Bn(v, m), v.index = 0, v.sibling = null, v;
    }
    function i(v, m, g) {
      return v.index = g, e ? (g = v.alternate, g !== null ? (g = g.index, g < m ? (v.flags |= 2, m) : g) : (v.flags |= 2, m)) : (v.flags |= 1048576, m);
    }
    function a(v) {
      return e && v.alternate === null && (v.flags |= 2), v;
    }
    function f(v, m, g, L) {
      return m === null || m.tag !== 6 ? (m = ho(g, v.mode, L), m.return = v, m) : (m = l(m, g), m.return = v, m);
    }
    function p(v, m, g, L) {
      var q = g.type;
      return q === U ? _(v, m, g.props.children, L, g.key) : m !== null && (m.elementType === q || typeof q == "object" && q !== null && q.$$typeof === Ee && Da(q) === m.type) ? (L = l(m, g.props), L.ref = ol(v, m, g), L.return = v, L) : (L = Ni(g.type, g.key, g.props, null, v.mode, L), L.ref = ol(v, m, g), L.return = v, L);
    }
    function k(v, m, g, L) {
      return m === null || m.tag !== 4 || m.stateNode.containerInfo !== g.containerInfo || m.stateNode.implementation !== g.implementation ? (m = mo(g, v.mode, L), m.return = v, m) : (m = l(m, g.children || []), m.return = v, m);
    }
    function _(v, m, g, L, q) {
      return m === null || m.tag !== 7 ? (m = rr(g, v.mode, L, q), m.return = v, m) : (m = l(m, g), m.return = v, m);
    }
    function M(v, m, g) {
      if (typeof m == "string" && m !== "" || typeof m == "number") return m = ho("" + m, v.mode, g), m.return = v, m;
      if (typeof m == "object" && m !== null) {
        switch (m.$$typeof) {
          case G:
            return g = Ni(m.type, m.key, m.props, null, v.mode, g), g.ref = ol(v, null, m), g.return = v, g;
          case ge:
            return m = mo(m, v.mode, g), m.return = v, m;
          case Ee:
            var L = m._init;
            return M(v, L(m._payload), g);
        }
        if (ke(m) || Z(m)) return m = rr(m, v.mode, g, null), m.return = v, m;
        ei(v, m);
      }
      return null;
    }
    function E(v, m, g, L) {
      var q = m !== null ? m.key : null;
      if (typeof g == "string" && g !== "" || typeof g == "number") return q !== null ? null : f(v, m, "" + g, L);
      if (typeof g == "object" && g !== null) {
        switch (g.$$typeof) {
          case G:
            return g.key === q ? p(v, m, g, L) : null;
          case ge:
            return g.key === q ? k(v, m, g, L) : null;
          case Ee:
            return q = g._init, E(
              v,
              m,
              q(g._payload),
              L
            );
        }
        if (ke(g) || Z(g)) return q !== null ? null : _(v, m, g, L, null);
        ei(v, g);
      }
      return null;
    }
    function $(v, m, g, L, q) {
      if (typeof L == "string" && L !== "" || typeof L == "number") return v = v.get(g) || null, f(m, v, "" + L, q);
      if (typeof L == "object" && L !== null) {
        switch (L.$$typeof) {
          case G:
            return v = v.get(L.key === null ? g : L.key) || null, p(m, v, L, q);
          case ge:
            return v = v.get(L.key === null ? g : L.key) || null, k(m, v, L, q);
          case Ee:
            var ie = L._init;
            return $(v, m, g, ie(L._payload), q);
        }
        if (ke(L) || Z(L)) return v = v.get(g) || null, _(m, v, L, q, null);
        ei(m, L);
      }
      return null;
    }
    function K(v, m, g, L) {
      for (var q = null, ie = null, se = m, ce = m = 0, tt = null; se !== null && ce < g.length; ce++) {
        se.index > ce ? (tt = se, se = null) : tt = se.sibling;
        var _e = E(v, se, g[ce], L);
        if (_e === null) {
          se === null && (se = tt);
          break;
        }
        e && se && _e.alternate === null && t(v, se), m = i(_e, m, ce), ie === null ? q = _e : ie.sibling = _e, ie = _e, se = tt;
      }
      if (ce === g.length) return n(v, se), Be && Gn(v, ce), q;
      if (se === null) {
        for (; ce < g.length; ce++) se = M(v, g[ce], L), se !== null && (m = i(se, m, ce), ie === null ? q = se : ie.sibling = se, ie = se);
        return Be && Gn(v, ce), q;
      }
      for (se = r(v, se); ce < g.length; ce++) tt = $(se, v, ce, g[ce], L), tt !== null && (e && tt.alternate !== null && se.delete(tt.key === null ? ce : tt.key), m = i(tt, m, ce), ie === null ? q = tt : ie.sibling = tt, ie = tt);
      return e && se.forEach(function(Wn) {
        return t(v, Wn);
      }), Be && Gn(v, ce), q;
    }
    function X(v, m, g, L) {
      var q = Z(g);
      if (typeof q != "function") throw Error(u(150));
      if (g = q.call(g), g == null) throw Error(u(151));
      for (var ie = q = null, se = m, ce = m = 0, tt = null, _e = g.next(); se !== null && !_e.done; ce++, _e = g.next()) {
        se.index > ce ? (tt = se, se = null) : tt = se.sibling;
        var Wn = E(v, se, _e.value, L);
        if (Wn === null) {
          se === null && (se = tt);
          break;
        }
        e && se && Wn.alternate === null && t(v, se), m = i(Wn, m, ce), ie === null ? q = Wn : ie.sibling = Wn, ie = Wn, se = tt;
      }
      if (_e.done) return n(
        v,
        se
      ), Be && Gn(v, ce), q;
      if (se === null) {
        for (; !_e.done; ce++, _e = g.next()) _e = M(v, _e.value, L), _e !== null && (m = i(_e, m, ce), ie === null ? q = _e : ie.sibling = _e, ie = _e);
        return Be && Gn(v, ce), q;
      }
      for (se = r(v, se); !_e.done; ce++, _e = g.next()) _e = $(se, v, ce, _e.value, L), _e !== null && (e && _e.alternate !== null && se.delete(_e.key === null ? ce : _e.key), m = i(_e, m, ce), ie === null ? q = _e : ie.sibling = _e, ie = _e);
      return e && se.forEach(function(jf) {
        return t(v, jf);
      }), Be && Gn(v, ce), q;
    }
    function Ye(v, m, g, L) {
      if (typeof g == "object" && g !== null && g.type === U && g.key === null && (g = g.props.children), typeof g == "object" && g !== null) {
        switch (g.$$typeof) {
          case G:
            e: {
              for (var q = g.key, ie = m; ie !== null; ) {
                if (ie.key === q) {
                  if (q = g.type, q === U) {
                    if (ie.tag === 7) {
                      n(v, ie.sibling), m = l(ie, g.props.children), m.return = v, v = m;
                      break e;
                    }
                  } else if (ie.elementType === q || typeof q == "object" && q !== null && q.$$typeof === Ee && Da(q) === ie.type) {
                    n(v, ie.sibling), m = l(ie, g.props), m.ref = ol(v, ie, g), m.return = v, v = m;
                    break e;
                  }
                  n(v, ie);
                  break;
                } else t(v, ie);
                ie = ie.sibling;
              }
              g.type === U ? (m = rr(g.props.children, v.mode, L, g.key), m.return = v, v = m) : (L = Ni(g.type, g.key, g.props, null, v.mode, L), L.ref = ol(v, m, g), L.return = v, v = L);
            }
            return a(v);
          case ge:
            e: {
              for (ie = g.key; m !== null; ) {
                if (m.key === ie) if (m.tag === 4 && m.stateNode.containerInfo === g.containerInfo && m.stateNode.implementation === g.implementation) {
                  n(v, m.sibling), m = l(m, g.children || []), m.return = v, v = m;
                  break e;
                } else {
                  n(v, m);
                  break;
                }
                else t(v, m);
                m = m.sibling;
              }
              m = mo(g, v.mode, L), m.return = v, v = m;
            }
            return a(v);
          case Ee:
            return ie = g._init, Ye(v, m, ie(g._payload), L);
        }
        if (ke(g)) return K(v, m, g, L);
        if (Z(g)) return X(v, m, g, L);
        ei(v, g);
      }
      return typeof g == "string" && g !== "" || typeof g == "number" ? (g = "" + g, m !== null && m.tag === 6 ? (n(v, m.sibling), m = l(m, g), m.return = v, v = m) : (n(v, m), m = ho(g, v.mode, L), m.return = v, v = m), a(v)) : n(v, m);
    }
    return Ye;
  }
  var jr = Ia(!0), Fa = Ia(!1), ti = Ln(null), ni = null, Nr = null, js = null;
  function Ns() {
    js = Nr = ni = null;
  }
  function Cs(e) {
    var t = ti.current;
    $e(ti), e._currentValue = t;
  }
  function Es(e, t, n) {
    for (; e !== null; ) {
      var r = e.alternate;
      if ((e.childLanes & t) !== t ? (e.childLanes |= t, r !== null && (r.childLanes |= t)) : r !== null && (r.childLanes & t) !== t && (r.childLanes |= t), e === n) break;
      e = e.return;
    }
  }
  function Cr(e, t) {
    ni = e, js = Nr = null, e = e.dependencies, e !== null && e.firstContext !== null && ((e.lanes & t) !== 0 && (St = !0), e.firstContext = null);
  }
  function At(e) {
    var t = e._currentValue;
    if (js !== e) if (e = { context: e, memoizedValue: t, next: null }, Nr === null) {
      if (ni === null) throw Error(u(308));
      Nr = e, ni.dependencies = { lanes: 0, firstContext: e };
    } else Nr = Nr.next = e;
    return t;
  }
  var Zn = null;
  function _s(e) {
    Zn === null ? Zn = [e] : Zn.push(e);
  }
  function $a(e, t, n, r) {
    var l = t.interleaved;
    return l === null ? (n.next = n, _s(t)) : (n.next = l.next, l.next = n), t.interleaved = n, yn(e, r);
  }
  function yn(e, t) {
    e.lanes |= t;
    var n = e.alternate;
    for (n !== null && (n.lanes |= t), n = e, e = e.return; e !== null; ) e.childLanes |= t, n = e.alternate, n !== null && (n.childLanes |= t), n = e, e = e.return;
    return n.tag === 3 ? n.stateNode : null;
  }
  var An = !1;
  function Ms(e) {
    e.updateQueue = { baseState: e.memoizedState, firstBaseUpdate: null, lastBaseUpdate: null, shared: { pending: null, interleaved: null, lanes: 0 }, effects: null };
  }
  function Ua(e, t) {
    e = e.updateQueue, t.updateQueue === e && (t.updateQueue = { baseState: e.baseState, firstBaseUpdate: e.firstBaseUpdate, lastBaseUpdate: e.lastBaseUpdate, shared: e.shared, effects: e.effects });
  }
  function gn(e, t) {
    return { eventTime: e, lane: t, tag: 0, payload: null, callback: null, next: null };
  }
  function On(e, t, n) {
    var r = e.updateQueue;
    if (r === null) return null;
    if (r = r.shared, (je & 2) !== 0) {
      var l = r.pending;
      return l === null ? t.next = t : (t.next = l.next, l.next = t), r.pending = t, yn(e, n);
    }
    return l = r.interleaved, l === null ? (t.next = t, _s(r)) : (t.next = l.next, l.next = t), r.interleaved = t, yn(e, n);
  }
  function ri(e, t, n) {
    if (t = t.updateQueue, t !== null && (t = t.shared, (n & 4194240) !== 0)) {
      var r = t.lanes;
      r &= e.pendingLanes, n |= r, t.lanes = n, Wi(e, n);
    }
  }
  function Ba(e, t) {
    var n = e.updateQueue, r = e.alternate;
    if (r !== null && (r = r.updateQueue, n === r)) {
      var l = null, i = null;
      if (n = n.firstBaseUpdate, n !== null) {
        do {
          var a = { eventTime: n.eventTime, lane: n.lane, tag: n.tag, payload: n.payload, callback: n.callback, next: null };
          i === null ? l = i = a : i = i.next = a, n = n.next;
        } while (n !== null);
        i === null ? l = i = t : i = i.next = t;
      } else l = i = t;
      n = { baseState: r.baseState, firstBaseUpdate: l, lastBaseUpdate: i, shared: r.shared, effects: r.effects }, e.updateQueue = n;
      return;
    }
    e = n.lastBaseUpdate, e === null ? n.firstBaseUpdate = t : e.next = t, n.lastBaseUpdate = t;
  }
  function li(e, t, n, r) {
    var l = e.updateQueue;
    An = !1;
    var i = l.firstBaseUpdate, a = l.lastBaseUpdate, f = l.shared.pending;
    if (f !== null) {
      l.shared.pending = null;
      var p = f, k = p.next;
      p.next = null, a === null ? i = k : a.next = k, a = p;
      var _ = e.alternate;
      _ !== null && (_ = _.updateQueue, f = _.lastBaseUpdate, f !== a && (f === null ? _.firstBaseUpdate = k : f.next = k, _.lastBaseUpdate = p));
    }
    if (i !== null) {
      var M = l.baseState;
      a = 0, _ = k = p = null, f = i;
      do {
        var E = f.lane, $ = f.eventTime;
        if ((r & E) === E) {
          _ !== null && (_ = _.next = {
            eventTime: $,
            lane: 0,
            tag: f.tag,
            payload: f.payload,
            callback: f.callback,
            next: null
          });
          e: {
            var K = e, X = f;
            switch (E = t, $ = n, X.tag) {
              case 1:
                if (K = X.payload, typeof K == "function") {
                  M = K.call($, M, E);
                  break e;
                }
                M = K;
                break e;
              case 3:
                K.flags = K.flags & -65537 | 128;
              case 0:
                if (K = X.payload, E = typeof K == "function" ? K.call($, M, E) : K, E == null) break e;
                M = O({}, M, E);
                break e;
              case 2:
                An = !0;
            }
          }
          f.callback !== null && f.lane !== 0 && (e.flags |= 64, E = l.effects, E === null ? l.effects = [f] : E.push(f));
        } else $ = { eventTime: $, lane: E, tag: f.tag, payload: f.payload, callback: f.callback, next: null }, _ === null ? (k = _ = $, p = M) : _ = _.next = $, a |= E;
        if (f = f.next, f === null) {
          if (f = l.shared.pending, f === null) break;
          E = f, f = E.next, E.next = null, l.lastBaseUpdate = E, l.shared.pending = null;
        }
      } while (!0);
      if (_ === null && (p = M), l.baseState = p, l.firstBaseUpdate = k, l.lastBaseUpdate = _, t = l.shared.interleaved, t !== null) {
        l = t;
        do
          a |= l.lane, l = l.next;
        while (l !== t);
      } else i === null && (l.shared.lanes = 0);
      bn |= a, e.lanes = a, e.memoizedState = M;
    }
  }
  function Wa(e, t, n) {
    if (e = t.effects, t.effects = null, e !== null) for (t = 0; t < e.length; t++) {
      var r = e[t], l = r.callback;
      if (l !== null) {
        if (r.callback = null, r = n, typeof l != "function") throw Error(u(191, l));
        l.call(r);
      }
    }
  }
  var al = {}, nn = Ln(al), ul = Ln(al), cl = Ln(al);
  function qn(e) {
    if (e === al) throw Error(u(174));
    return e;
  }
  function Rs(e, t) {
    switch (Ie(cl, t), Ie(ul, e), Ie(nn, al), e = t.nodeType, e) {
      case 9:
      case 11:
        t = (t = t.documentElement) ? t.namespaceURI : an(null, "");
        break;
      default:
        e = e === 8 ? t.parentNode : t, t = e.namespaceURI || null, e = e.tagName, t = an(t, e);
    }
    $e(nn), Ie(nn, t);
  }
  function Er() {
    $e(nn), $e(ul), $e(cl);
  }
  function Ha(e) {
    qn(cl.current);
    var t = qn(nn.current), n = an(t, e.type);
    t !== n && (Ie(ul, e), Ie(nn, n));
  }
  function Ps(e) {
    ul.current === e && ($e(nn), $e(ul));
  }
  var We = Ln(0);
  function ii(e) {
    for (var t = e; t !== null; ) {
      if (t.tag === 13) {
        var n = t.memoizedState;
        if (n !== null && (n = n.dehydrated, n === null || n.data === "$?" || n.data === "$!")) return t;
      } else if (t.tag === 19 && t.memoizedProps.revealOrder !== void 0) {
        if ((t.flags & 128) !== 0) return t;
      } else if (t.child !== null) {
        t.child.return = t, t = t.child;
        continue;
      }
      if (t === e) break;
      for (; t.sibling === null; ) {
        if (t.return === null || t.return === e) return null;
        t = t.return;
      }
      t.sibling.return = t.return, t = t.sibling;
    }
    return null;
  }
  var Ls = [];
  function Ts() {
    for (var e = 0; e < Ls.length; e++) Ls[e]._workInProgressVersionPrimary = null;
    Ls.length = 0;
  }
  var si = ne.ReactCurrentDispatcher, zs = ne.ReactCurrentBatchConfig, Jn = 0, He = null, Ze = null, be = null, oi = !1, dl = !1, fl = 0, Vd = 0;
  function ut() {
    throw Error(u(321));
  }
  function As(e, t) {
    if (t === null) return !1;
    for (var n = 0; n < t.length && n < e.length; n++) if (!Vt(e[n], t[n])) return !1;
    return !0;
  }
  function Os(e, t, n, r, l, i) {
    if (Jn = i, He = t, t.memoizedState = null, t.updateQueue = null, t.lanes = 0, si.current = e === null || e.memoizedState === null ? Xd : Gd, e = n(r, l), dl) {
      i = 0;
      do {
        if (dl = !1, fl = 0, 25 <= i) throw Error(u(301));
        i += 1, be = Ze = null, t.updateQueue = null, si.current = Zd, e = n(r, l);
      } while (dl);
    }
    if (si.current = ci, t = Ze !== null && Ze.next !== null, Jn = 0, be = Ze = He = null, oi = !1, t) throw Error(u(300));
    return e;
  }
  function Ds() {
    var e = fl !== 0;
    return fl = 0, e;
  }
  function rn() {
    var e = { memoizedState: null, baseState: null, baseQueue: null, queue: null, next: null };
    return be === null ? He.memoizedState = be = e : be = be.next = e, be;
  }
  function Ot() {
    if (Ze === null) {
      var e = He.alternate;
      e = e !== null ? e.memoizedState : null;
    } else e = Ze.next;
    var t = be === null ? He.memoizedState : be.next;
    if (t !== null) be = t, Ze = e;
    else {
      if (e === null) throw Error(u(310));
      Ze = e, e = { memoizedState: Ze.memoizedState, baseState: Ze.baseState, baseQueue: Ze.baseQueue, queue: Ze.queue, next: null }, be === null ? He.memoizedState = be = e : be = be.next = e;
    }
    return be;
  }
  function pl(e, t) {
    return typeof t == "function" ? t(e) : t;
  }
  function Is(e) {
    var t = Ot(), n = t.queue;
    if (n === null) throw Error(u(311));
    n.lastRenderedReducer = e;
    var r = Ze, l = r.baseQueue, i = n.pending;
    if (i !== null) {
      if (l !== null) {
        var a = l.next;
        l.next = i.next, i.next = a;
      }
      r.baseQueue = l = i, n.pending = null;
    }
    if (l !== null) {
      i = l.next, r = r.baseState;
      var f = a = null, p = null, k = i;
      do {
        var _ = k.lane;
        if ((Jn & _) === _) p !== null && (p = p.next = { lane: 0, action: k.action, hasEagerState: k.hasEagerState, eagerState: k.eagerState, next: null }), r = k.hasEagerState ? k.eagerState : e(r, k.action);
        else {
          var M = {
            lane: _,
            action: k.action,
            hasEagerState: k.hasEagerState,
            eagerState: k.eagerState,
            next: null
          };
          p === null ? (f = p = M, a = r) : p = p.next = M, He.lanes |= _, bn |= _;
        }
        k = k.next;
      } while (k !== null && k !== i);
      p === null ? a = r : p.next = f, Vt(r, t.memoizedState) || (St = !0), t.memoizedState = r, t.baseState = a, t.baseQueue = p, n.lastRenderedState = r;
    }
    if (e = n.interleaved, e !== null) {
      l = e;
      do
        i = l.lane, He.lanes |= i, bn |= i, l = l.next;
      while (l !== e);
    } else l === null && (n.lanes = 0);
    return [t.memoizedState, n.dispatch];
  }
  function Fs(e) {
    var t = Ot(), n = t.queue;
    if (n === null) throw Error(u(311));
    n.lastRenderedReducer = e;
    var r = n.dispatch, l = n.pending, i = t.memoizedState;
    if (l !== null) {
      n.pending = null;
      var a = l = l.next;
      do
        i = e(i, a.action), a = a.next;
      while (a !== l);
      Vt(i, t.memoizedState) || (St = !0), t.memoizedState = i, t.baseQueue === null && (t.baseState = i), n.lastRenderedState = i;
    }
    return [i, r];
  }
  function Va() {
  }
  function Qa(e, t) {
    var n = He, r = Ot(), l = t(), i = !Vt(r.memoizedState, l);
    if (i && (r.memoizedState = l, St = !0), r = r.queue, $s(Xa.bind(null, n, r, e), [e]), r.getSnapshot !== t || i || be !== null && be.memoizedState.tag & 1) {
      if (n.flags |= 2048, hl(9, Ya.bind(null, n, r, l, t), void 0, null), et === null) throw Error(u(349));
      (Jn & 30) !== 0 || Ka(n, t, l);
    }
    return l;
  }
  function Ka(e, t, n) {
    e.flags |= 16384, e = { getSnapshot: t, value: n }, t = He.updateQueue, t === null ? (t = { lastEffect: null, stores: null }, He.updateQueue = t, t.stores = [e]) : (n = t.stores, n === null ? t.stores = [e] : n.push(e));
  }
  function Ya(e, t, n, r) {
    t.value = n, t.getSnapshot = r, Ga(t) && Za(e);
  }
  function Xa(e, t, n) {
    return n(function() {
      Ga(t) && Za(e);
    });
  }
  function Ga(e) {
    var t = e.getSnapshot;
    e = e.value;
    try {
      var n = t();
      return !Vt(e, n);
    } catch {
      return !0;
    }
  }
  function Za(e) {
    var t = yn(e, 1);
    t !== null && Gt(t, e, 1, -1);
  }
  function qa(e) {
    var t = rn();
    return typeof e == "function" && (e = e()), t.memoizedState = t.baseState = e, e = { pending: null, interleaved: null, lanes: 0, dispatch: null, lastRenderedReducer: pl, lastRenderedState: e }, t.queue = e, e = e.dispatch = Yd.bind(null, He, e), [t.memoizedState, e];
  }
  function hl(e, t, n, r) {
    return e = { tag: e, create: t, destroy: n, deps: r, next: null }, t = He.updateQueue, t === null ? (t = { lastEffect: null, stores: null }, He.updateQueue = t, t.lastEffect = e.next = e) : (n = t.lastEffect, n === null ? t.lastEffect = e.next = e : (r = n.next, n.next = e, e.next = r, t.lastEffect = e)), e;
  }
  function Ja() {
    return Ot().memoizedState;
  }
  function ai(e, t, n, r) {
    var l = rn();
    He.flags |= e, l.memoizedState = hl(1 | t, n, void 0, r === void 0 ? null : r);
  }
  function ui(e, t, n, r) {
    var l = Ot();
    r = r === void 0 ? null : r;
    var i = void 0;
    if (Ze !== null) {
      var a = Ze.memoizedState;
      if (i = a.destroy, r !== null && As(r, a.deps)) {
        l.memoizedState = hl(t, n, i, r);
        return;
      }
    }
    He.flags |= e, l.memoizedState = hl(1 | t, n, i, r);
  }
  function ba(e, t) {
    return ai(8390656, 8, e, t);
  }
  function $s(e, t) {
    return ui(2048, 8, e, t);
  }
  function eu(e, t) {
    return ui(4, 2, e, t);
  }
  function tu(e, t) {
    return ui(4, 4, e, t);
  }
  function nu(e, t) {
    if (typeof t == "function") return e = e(), t(e), function() {
      t(null);
    };
    if (t != null) return e = e(), t.current = e, function() {
      t.current = null;
    };
  }
  function ru(e, t, n) {
    return n = n != null ? n.concat([e]) : null, ui(4, 4, nu.bind(null, t, e), n);
  }
  function Us() {
  }
  function lu(e, t) {
    var n = Ot();
    t = t === void 0 ? null : t;
    var r = n.memoizedState;
    return r !== null && t !== null && As(t, r[1]) ? r[0] : (n.memoizedState = [e, t], e);
  }
  function iu(e, t) {
    var n = Ot();
    t = t === void 0 ? null : t;
    var r = n.memoizedState;
    return r !== null && t !== null && As(t, r[1]) ? r[0] : (e = e(), n.memoizedState = [e, t], e);
  }
  function su(e, t, n) {
    return (Jn & 21) === 0 ? (e.baseState && (e.baseState = !1, St = !0), e.memoizedState = n) : (Vt(n, t) || (n = Do(), He.lanes |= n, bn |= n, e.baseState = !0), t);
  }
  function Qd(e, t) {
    var n = Te;
    Te = n !== 0 && 4 > n ? n : 4, e(!0);
    var r = zs.transition;
    zs.transition = {};
    try {
      e(!1), t();
    } finally {
      Te = n, zs.transition = r;
    }
  }
  function ou() {
    return Ot().memoizedState;
  }
  function Kd(e, t, n) {
    var r = $n(e);
    if (n = { lane: r, action: n, hasEagerState: !1, eagerState: null, next: null }, au(e)) uu(t, n);
    else if (n = $a(e, t, n, r), n !== null) {
      var l = ht();
      Gt(n, e, r, l), cu(n, t, r);
    }
  }
  function Yd(e, t, n) {
    var r = $n(e), l = { lane: r, action: n, hasEagerState: !1, eagerState: null, next: null };
    if (au(e)) uu(t, l);
    else {
      var i = e.alternate;
      if (e.lanes === 0 && (i === null || i.lanes === 0) && (i = t.lastRenderedReducer, i !== null)) try {
        var a = t.lastRenderedState, f = i(a, n);
        if (l.hasEagerState = !0, l.eagerState = f, Vt(f, a)) {
          var p = t.interleaved;
          p === null ? (l.next = l, _s(t)) : (l.next = p.next, p.next = l), t.interleaved = l;
          return;
        }
      } catch {
      } finally {
      }
      n = $a(e, t, l, r), n !== null && (l = ht(), Gt(n, e, r, l), cu(n, t, r));
    }
  }
  function au(e) {
    var t = e.alternate;
    return e === He || t !== null && t === He;
  }
  function uu(e, t) {
    dl = oi = !0;
    var n = e.pending;
    n === null ? t.next = t : (t.next = n.next, n.next = t), e.pending = t;
  }
  function cu(e, t, n) {
    if ((n & 4194240) !== 0) {
      var r = t.lanes;
      r &= e.pendingLanes, n |= r, t.lanes = n, Wi(e, n);
    }
  }
  var ci = { readContext: At, useCallback: ut, useContext: ut, useEffect: ut, useImperativeHandle: ut, useInsertionEffect: ut, useLayoutEffect: ut, useMemo: ut, useReducer: ut, useRef: ut, useState: ut, useDebugValue: ut, useDeferredValue: ut, useTransition: ut, useMutableSource: ut, useSyncExternalStore: ut, useId: ut, unstable_isNewReconciler: !1 }, Xd = { readContext: At, useCallback: function(e, t) {
    return rn().memoizedState = [e, t === void 0 ? null : t], e;
  }, useContext: At, useEffect: ba, useImperativeHandle: function(e, t, n) {
    return n = n != null ? n.concat([e]) : null, ai(
      4194308,
      4,
      nu.bind(null, t, e),
      n
    );
  }, useLayoutEffect: function(e, t) {
    return ai(4194308, 4, e, t);
  }, useInsertionEffect: function(e, t) {
    return ai(4, 2, e, t);
  }, useMemo: function(e, t) {
    var n = rn();
    return t = t === void 0 ? null : t, e = e(), n.memoizedState = [e, t], e;
  }, useReducer: function(e, t, n) {
    var r = rn();
    return t = n !== void 0 ? n(t) : t, r.memoizedState = r.baseState = t, e = { pending: null, interleaved: null, lanes: 0, dispatch: null, lastRenderedReducer: e, lastRenderedState: t }, r.queue = e, e = e.dispatch = Kd.bind(null, He, e), [r.memoizedState, e];
  }, useRef: function(e) {
    var t = rn();
    return e = { current: e }, t.memoizedState = e;
  }, useState: qa, useDebugValue: Us, useDeferredValue: function(e) {
    return rn().memoizedState = e;
  }, useTransition: function() {
    var e = qa(!1), t = e[0];
    return e = Qd.bind(null, e[1]), rn().memoizedState = e, [t, e];
  }, useMutableSource: function() {
  }, useSyncExternalStore: function(e, t, n) {
    var r = He, l = rn();
    if (Be) {
      if (n === void 0) throw Error(u(407));
      n = n();
    } else {
      if (n = t(), et === null) throw Error(u(349));
      (Jn & 30) !== 0 || Ka(r, t, n);
    }
    l.memoizedState = n;
    var i = { value: n, getSnapshot: t };
    return l.queue = i, ba(Xa.bind(
      null,
      r,
      i,
      e
    ), [e]), r.flags |= 2048, hl(9, Ya.bind(null, r, i, n, t), void 0, null), n;
  }, useId: function() {
    var e = rn(), t = et.identifierPrefix;
    if (Be) {
      var n = vn, r = mn;
      n = (r & ~(1 << 32 - Ht(r) - 1)).toString(32) + n, t = ":" + t + "R" + n, n = fl++, 0 < n && (t += "H" + n.toString(32)), t += ":";
    } else n = Vd++, t = ":" + t + "r" + n.toString(32) + ":";
    return e.memoizedState = t;
  }, unstable_isNewReconciler: !1 }, Gd = {
    readContext: At,
    useCallback: lu,
    useContext: At,
    useEffect: $s,
    useImperativeHandle: ru,
    useInsertionEffect: eu,
    useLayoutEffect: tu,
    useMemo: iu,
    useReducer: Is,
    useRef: Ja,
    useState: function() {
      return Is(pl);
    },
    useDebugValue: Us,
    useDeferredValue: function(e) {
      var t = Ot();
      return su(t, Ze.memoizedState, e);
    },
    useTransition: function() {
      var e = Is(pl)[0], t = Ot().memoizedState;
      return [e, t];
    },
    useMutableSource: Va,
    useSyncExternalStore: Qa,
    useId: ou,
    unstable_isNewReconciler: !1
  }, Zd = { readContext: At, useCallback: lu, useContext: At, useEffect: $s, useImperativeHandle: ru, useInsertionEffect: eu, useLayoutEffect: tu, useMemo: iu, useReducer: Fs, useRef: Ja, useState: function() {
    return Fs(pl);
  }, useDebugValue: Us, useDeferredValue: function(e) {
    var t = Ot();
    return Ze === null ? t.memoizedState = e : su(t, Ze.memoizedState, e);
  }, useTransition: function() {
    var e = Fs(pl)[0], t = Ot().memoizedState;
    return [e, t];
  }, useMutableSource: Va, useSyncExternalStore: Qa, useId: ou, unstable_isNewReconciler: !1 };
  function Kt(e, t) {
    if (e && e.defaultProps) {
      t = O({}, t), e = e.defaultProps;
      for (var n in e) t[n] === void 0 && (t[n] = e[n]);
      return t;
    }
    return t;
  }
  function Bs(e, t, n, r) {
    t = e.memoizedState, n = n(r, t), n = n == null ? t : O({}, t, n), e.memoizedState = n, e.lanes === 0 && (e.updateQueue.baseState = n);
  }
  var di = { isMounted: function(e) {
    return (e = e._reactInternals) ? gt(e) === e : !1;
  }, enqueueSetState: function(e, t, n) {
    e = e._reactInternals;
    var r = ht(), l = $n(e), i = gn(r, l);
    i.payload = t, n != null && (i.callback = n), t = On(e, i, l), t !== null && (Gt(t, e, l, r), ri(t, e, l));
  }, enqueueReplaceState: function(e, t, n) {
    e = e._reactInternals;
    var r = ht(), l = $n(e), i = gn(r, l);
    i.tag = 1, i.payload = t, n != null && (i.callback = n), t = On(e, i, l), t !== null && (Gt(t, e, l, r), ri(t, e, l));
  }, enqueueForceUpdate: function(e, t) {
    e = e._reactInternals;
    var n = ht(), r = $n(e), l = gn(n, r);
    l.tag = 2, t != null && (l.callback = t), t = On(e, l, r), t !== null && (Gt(t, e, r, n), ri(t, e, r));
  } };
  function du(e, t, n, r, l, i, a) {
    return e = e.stateNode, typeof e.shouldComponentUpdate == "function" ? e.shouldComponentUpdate(r, i, a) : t.prototype && t.prototype.isPureReactComponent ? !el(n, r) || !el(l, i) : !0;
  }
  function fu(e, t, n) {
    var r = !1, l = Tn, i = t.contextType;
    return typeof i == "object" && i !== null ? i = At(i) : (l = kt(t) ? Yn : at.current, r = t.contextTypes, i = (r = r != null) ? wr(e, l) : Tn), t = new t(n, i), e.memoizedState = t.state !== null && t.state !== void 0 ? t.state : null, t.updater = di, e.stateNode = t, t._reactInternals = e, r && (e = e.stateNode, e.__reactInternalMemoizedUnmaskedChildContext = l, e.__reactInternalMemoizedMaskedChildContext = i), t;
  }
  function pu(e, t, n, r) {
    e = t.state, typeof t.componentWillReceiveProps == "function" && t.componentWillReceiveProps(n, r), typeof t.UNSAFE_componentWillReceiveProps == "function" && t.UNSAFE_componentWillReceiveProps(n, r), t.state !== e && di.enqueueReplaceState(t, t.state, null);
  }
  function Ws(e, t, n, r) {
    var l = e.stateNode;
    l.props = n, l.state = e.memoizedState, l.refs = {}, Ms(e);
    var i = t.contextType;
    typeof i == "object" && i !== null ? l.context = At(i) : (i = kt(t) ? Yn : at.current, l.context = wr(e, i)), l.state = e.memoizedState, i = t.getDerivedStateFromProps, typeof i == "function" && (Bs(e, t, i, n), l.state = e.memoizedState), typeof t.getDerivedStateFromProps == "function" || typeof l.getSnapshotBeforeUpdate == "function" || typeof l.UNSAFE_componentWillMount != "function" && typeof l.componentWillMount != "function" || (t = l.state, typeof l.componentWillMount == "function" && l.componentWillMount(), typeof l.UNSAFE_componentWillMount == "function" && l.UNSAFE_componentWillMount(), t !== l.state && di.enqueueReplaceState(l, l.state, null), li(e, n, l, r), l.state = e.memoizedState), typeof l.componentDidMount == "function" && (e.flags |= 4194308);
  }
  function _r(e, t) {
    try {
      var n = "", r = t;
      do
        n += N(r), r = r.return;
      while (r);
      var l = n;
    } catch (i) {
      l = `
Error generating stack: ` + i.message + `
` + i.stack;
    }
    return { value: e, source: t, stack: l, digest: null };
  }
  function Hs(e, t, n) {
    return { value: e, source: null, stack: n ?? null, digest: t ?? null };
  }
  function Vs(e, t) {
    try {
      console.error(t.value);
    } catch (n) {
      setTimeout(function() {
        throw n;
      });
    }
  }
  var qd = typeof WeakMap == "function" ? WeakMap : Map;
  function hu(e, t, n) {
    n = gn(-1, n), n.tag = 3, n.payload = { element: null };
    var r = t.value;
    return n.callback = function() {
      gi || (gi = !0, io = r), Vs(e, t);
    }, n;
  }
  function mu(e, t, n) {
    n = gn(-1, n), n.tag = 3;
    var r = e.type.getDerivedStateFromError;
    if (typeof r == "function") {
      var l = t.value;
      n.payload = function() {
        return r(l);
      }, n.callback = function() {
        Vs(e, t);
      };
    }
    var i = e.stateNode;
    return i !== null && typeof i.componentDidCatch == "function" && (n.callback = function() {
      Vs(e, t), typeof r != "function" && (In === null ? In = /* @__PURE__ */ new Set([this]) : In.add(this));
      var a = t.stack;
      this.componentDidCatch(t.value, { componentStack: a !== null ? a : "" });
    }), n;
  }
  function vu(e, t, n) {
    var r = e.pingCache;
    if (r === null) {
      r = e.pingCache = new qd();
      var l = /* @__PURE__ */ new Set();
      r.set(t, l);
    } else l = r.get(t), l === void 0 && (l = /* @__PURE__ */ new Set(), r.set(t, l));
    l.has(n) || (l.add(n), e = ff.bind(null, e, t, n), t.then(e, e));
  }
  function yu(e) {
    do {
      var t;
      if ((t = e.tag === 13) && (t = e.memoizedState, t = t !== null ? t.dehydrated !== null : !0), t) return e;
      e = e.return;
    } while (e !== null);
    return null;
  }
  function gu(e, t, n, r, l) {
    return (e.mode & 1) === 0 ? (e === t ? e.flags |= 65536 : (e.flags |= 128, n.flags |= 131072, n.flags &= -52805, n.tag === 1 && (n.alternate === null ? n.tag = 17 : (t = gn(-1, 1), t.tag = 2, On(n, t, 1))), n.lanes |= 1), e) : (e.flags |= 65536, e.lanes = l, e);
  }
  var Jd = ne.ReactCurrentOwner, St = !1;
  function pt(e, t, n, r) {
    t.child = e === null ? Fa(t, null, n, r) : jr(t, e.child, n, r);
  }
  function wu(e, t, n, r, l) {
    n = n.render;
    var i = t.ref;
    return Cr(t, l), r = Os(e, t, n, r, i, l), n = Ds(), e !== null && !St ? (t.updateQueue = e.updateQueue, t.flags &= -2053, e.lanes &= ~l, wn(e, t, l)) : (Be && n && gs(t), t.flags |= 1, pt(e, t, r, l), t.child);
  }
  function xu(e, t, n, r, l) {
    if (e === null) {
      var i = n.type;
      return typeof i == "function" && !po(i) && i.defaultProps === void 0 && n.compare === null && n.defaultProps === void 0 ? (t.tag = 15, t.type = i, ku(e, t, i, r, l)) : (e = Ni(n.type, null, r, t, t.mode, l), e.ref = t.ref, e.return = t, t.child = e);
    }
    if (i = e.child, (e.lanes & l) === 0) {
      var a = i.memoizedProps;
      if (n = n.compare, n = n !== null ? n : el, n(a, r) && e.ref === t.ref) return wn(e, t, l);
    }
    return t.flags |= 1, e = Bn(i, r), e.ref = t.ref, e.return = t, t.child = e;
  }
  function ku(e, t, n, r, l) {
    if (e !== null) {
      var i = e.memoizedProps;
      if (el(i, r) && e.ref === t.ref) if (St = !1, t.pendingProps = r = i, (e.lanes & l) !== 0) (e.flags & 131072) !== 0 && (St = !0);
      else return t.lanes = e.lanes, wn(e, t, l);
    }
    return Qs(e, t, n, r, l);
  }
  function Su(e, t, n) {
    var r = t.pendingProps, l = r.children, i = e !== null ? e.memoizedState : null;
    if (r.mode === "hidden") if ((t.mode & 1) === 0) t.memoizedState = { baseLanes: 0, cachePool: null, transitions: null }, Ie(Rr, Lt), Lt |= n;
    else {
      if ((n & 1073741824) === 0) return e = i !== null ? i.baseLanes | n : n, t.lanes = t.childLanes = 1073741824, t.memoizedState = { baseLanes: e, cachePool: null, transitions: null }, t.updateQueue = null, Ie(Rr, Lt), Lt |= e, null;
      t.memoizedState = { baseLanes: 0, cachePool: null, transitions: null }, r = i !== null ? i.baseLanes : n, Ie(Rr, Lt), Lt |= r;
    }
    else i !== null ? (r = i.baseLanes | n, t.memoizedState = null) : r = n, Ie(Rr, Lt), Lt |= r;
    return pt(e, t, l, n), t.child;
  }
  function ju(e, t) {
    var n = t.ref;
    (e === null && n !== null || e !== null && e.ref !== n) && (t.flags |= 512, t.flags |= 2097152);
  }
  function Qs(e, t, n, r, l) {
    var i = kt(n) ? Yn : at.current;
    return i = wr(t, i), Cr(t, l), n = Os(e, t, n, r, i, l), r = Ds(), e !== null && !St ? (t.updateQueue = e.updateQueue, t.flags &= -2053, e.lanes &= ~l, wn(e, t, l)) : (Be && r && gs(t), t.flags |= 1, pt(e, t, n, l), t.child);
  }
  function Nu(e, t, n, r, l) {
    if (kt(n)) {
      var i = !0;
      Gl(t);
    } else i = !1;
    if (Cr(t, l), t.stateNode === null) pi(e, t), fu(t, n, r), Ws(t, n, r, l), r = !0;
    else if (e === null) {
      var a = t.stateNode, f = t.memoizedProps;
      a.props = f;
      var p = a.context, k = n.contextType;
      typeof k == "object" && k !== null ? k = At(k) : (k = kt(n) ? Yn : at.current, k = wr(t, k));
      var _ = n.getDerivedStateFromProps, M = typeof _ == "function" || typeof a.getSnapshotBeforeUpdate == "function";
      M || typeof a.UNSAFE_componentWillReceiveProps != "function" && typeof a.componentWillReceiveProps != "function" || (f !== r || p !== k) && pu(t, a, r, k), An = !1;
      var E = t.memoizedState;
      a.state = E, li(t, r, a, l), p = t.memoizedState, f !== r || E !== p || xt.current || An ? (typeof _ == "function" && (Bs(t, n, _, r), p = t.memoizedState), (f = An || du(t, n, f, r, E, p, k)) ? (M || typeof a.UNSAFE_componentWillMount != "function" && typeof a.componentWillMount != "function" || (typeof a.componentWillMount == "function" && a.componentWillMount(), typeof a.UNSAFE_componentWillMount == "function" && a.UNSAFE_componentWillMount()), typeof a.componentDidMount == "function" && (t.flags |= 4194308)) : (typeof a.componentDidMount == "function" && (t.flags |= 4194308), t.memoizedProps = r, t.memoizedState = p), a.props = r, a.state = p, a.context = k, r = f) : (typeof a.componentDidMount == "function" && (t.flags |= 4194308), r = !1);
    } else {
      a = t.stateNode, Ua(e, t), f = t.memoizedProps, k = t.type === t.elementType ? f : Kt(t.type, f), a.props = k, M = t.pendingProps, E = a.context, p = n.contextType, typeof p == "object" && p !== null ? p = At(p) : (p = kt(n) ? Yn : at.current, p = wr(t, p));
      var $ = n.getDerivedStateFromProps;
      (_ = typeof $ == "function" || typeof a.getSnapshotBeforeUpdate == "function") || typeof a.UNSAFE_componentWillReceiveProps != "function" && typeof a.componentWillReceiveProps != "function" || (f !== M || E !== p) && pu(t, a, r, p), An = !1, E = t.memoizedState, a.state = E, li(t, r, a, l);
      var K = t.memoizedState;
      f !== M || E !== K || xt.current || An ? (typeof $ == "function" && (Bs(t, n, $, r), K = t.memoizedState), (k = An || du(t, n, k, r, E, K, p) || !1) ? (_ || typeof a.UNSAFE_componentWillUpdate != "function" && typeof a.componentWillUpdate != "function" || (typeof a.componentWillUpdate == "function" && a.componentWillUpdate(r, K, p), typeof a.UNSAFE_componentWillUpdate == "function" && a.UNSAFE_componentWillUpdate(r, K, p)), typeof a.componentDidUpdate == "function" && (t.flags |= 4), typeof a.getSnapshotBeforeUpdate == "function" && (t.flags |= 1024)) : (typeof a.componentDidUpdate != "function" || f === e.memoizedProps && E === e.memoizedState || (t.flags |= 4), typeof a.getSnapshotBeforeUpdate != "function" || f === e.memoizedProps && E === e.memoizedState || (t.flags |= 1024), t.memoizedProps = r, t.memoizedState = K), a.props = r, a.state = K, a.context = p, r = k) : (typeof a.componentDidUpdate != "function" || f === e.memoizedProps && E === e.memoizedState || (t.flags |= 4), typeof a.getSnapshotBeforeUpdate != "function" || f === e.memoizedProps && E === e.memoizedState || (t.flags |= 1024), r = !1);
    }
    return Ks(e, t, n, r, i, l);
  }
  function Ks(e, t, n, r, l, i) {
    ju(e, t);
    var a = (t.flags & 128) !== 0;
    if (!r && !a) return l && Ra(t, n, !1), wn(e, t, i);
    r = t.stateNode, Jd.current = t;
    var f = a && typeof n.getDerivedStateFromError != "function" ? null : r.render();
    return t.flags |= 1, e !== null && a ? (t.child = jr(t, e.child, null, i), t.child = jr(t, null, f, i)) : pt(e, t, f, i), t.memoizedState = r.state, l && Ra(t, n, !0), t.child;
  }
  function Cu(e) {
    var t = e.stateNode;
    t.pendingContext ? _a(e, t.pendingContext, t.pendingContext !== t.context) : t.context && _a(e, t.context, !1), Rs(e, t.containerInfo);
  }
  function Eu(e, t, n, r, l) {
    return Sr(), Ss(l), t.flags |= 256, pt(e, t, n, r), t.child;
  }
  var Ys = { dehydrated: null, treeContext: null, retryLane: 0 };
  function Xs(e) {
    return { baseLanes: e, cachePool: null, transitions: null };
  }
  function _u(e, t, n) {
    var r = t.pendingProps, l = We.current, i = !1, a = (t.flags & 128) !== 0, f;
    if ((f = a) || (f = e !== null && e.memoizedState === null ? !1 : (l & 2) !== 0), f ? (i = !0, t.flags &= -129) : (e === null || e.memoizedState !== null) && (l |= 1), Ie(We, l & 1), e === null)
      return ks(t), e = t.memoizedState, e !== null && (e = e.dehydrated, e !== null) ? ((t.mode & 1) === 0 ? t.lanes = 1 : e.data === "$!" ? t.lanes = 8 : t.lanes = 1073741824, null) : (a = r.children, e = r.fallback, i ? (r = t.mode, i = t.child, a = { mode: "hidden", children: a }, (r & 1) === 0 && i !== null ? (i.childLanes = 0, i.pendingProps = a) : i = Ci(a, r, 0, null), e = rr(e, r, n, null), i.return = t, e.return = t, i.sibling = e, t.child = i, t.child.memoizedState = Xs(n), t.memoizedState = Ys, e) : Gs(t, a));
    if (l = e.memoizedState, l !== null && (f = l.dehydrated, f !== null)) return bd(e, t, a, r, f, l, n);
    if (i) {
      i = r.fallback, a = t.mode, l = e.child, f = l.sibling;
      var p = { mode: "hidden", children: r.children };
      return (a & 1) === 0 && t.child !== l ? (r = t.child, r.childLanes = 0, r.pendingProps = p, t.deletions = null) : (r = Bn(l, p), r.subtreeFlags = l.subtreeFlags & 14680064), f !== null ? i = Bn(f, i) : (i = rr(i, a, n, null), i.flags |= 2), i.return = t, r.return = t, r.sibling = i, t.child = r, r = i, i = t.child, a = e.child.memoizedState, a = a === null ? Xs(n) : { baseLanes: a.baseLanes | n, cachePool: null, transitions: a.transitions }, i.memoizedState = a, i.childLanes = e.childLanes & ~n, t.memoizedState = Ys, r;
    }
    return i = e.child, e = i.sibling, r = Bn(i, { mode: "visible", children: r.children }), (t.mode & 1) === 0 && (r.lanes = n), r.return = t, r.sibling = null, e !== null && (n = t.deletions, n === null ? (t.deletions = [e], t.flags |= 16) : n.push(e)), t.child = r, t.memoizedState = null, r;
  }
  function Gs(e, t) {
    return t = Ci({ mode: "visible", children: t }, e.mode, 0, null), t.return = e, e.child = t;
  }
  function fi(e, t, n, r) {
    return r !== null && Ss(r), jr(t, e.child, null, n), e = Gs(t, t.pendingProps.children), e.flags |= 2, t.memoizedState = null, e;
  }
  function bd(e, t, n, r, l, i, a) {
    if (n)
      return t.flags & 256 ? (t.flags &= -257, r = Hs(Error(u(422))), fi(e, t, a, r)) : t.memoizedState !== null ? (t.child = e.child, t.flags |= 128, null) : (i = r.fallback, l = t.mode, r = Ci({ mode: "visible", children: r.children }, l, 0, null), i = rr(i, l, a, null), i.flags |= 2, r.return = t, i.return = t, r.sibling = i, t.child = r, (t.mode & 1) !== 0 && jr(t, e.child, null, a), t.child.memoizedState = Xs(a), t.memoizedState = Ys, i);
    if ((t.mode & 1) === 0) return fi(e, t, a, null);
    if (l.data === "$!") {
      if (r = l.nextSibling && l.nextSibling.dataset, r) var f = r.dgst;
      return r = f, i = Error(u(419)), r = Hs(i, r, void 0), fi(e, t, a, r);
    }
    if (f = (a & e.childLanes) !== 0, St || f) {
      if (r = et, r !== null) {
        switch (a & -a) {
          case 4:
            l = 2;
            break;
          case 16:
            l = 8;
            break;
          case 64:
          case 128:
          case 256:
          case 512:
          case 1024:
          case 2048:
          case 4096:
          case 8192:
          case 16384:
          case 32768:
          case 65536:
          case 131072:
          case 262144:
          case 524288:
          case 1048576:
          case 2097152:
          case 4194304:
          case 8388608:
          case 16777216:
          case 33554432:
          case 67108864:
            l = 32;
            break;
          case 536870912:
            l = 268435456;
            break;
          default:
            l = 0;
        }
        l = (l & (r.suspendedLanes | a)) !== 0 ? 0 : l, l !== 0 && l !== i.retryLane && (i.retryLane = l, yn(e, l), Gt(r, e, l, -1));
      }
      return fo(), r = Hs(Error(u(421))), fi(e, t, a, r);
    }
    return l.data === "$?" ? (t.flags |= 128, t.child = e.child, t = pf.bind(null, e), l._reactRetry = t, null) : (e = i.treeContext, Pt = Pn(l.nextSibling), Rt = t, Be = !0, Qt = null, e !== null && (Tt[zt++] = mn, Tt[zt++] = vn, Tt[zt++] = Xn, mn = e.id, vn = e.overflow, Xn = t), t = Gs(t, r.children), t.flags |= 4096, t);
  }
  function Mu(e, t, n) {
    e.lanes |= t;
    var r = e.alternate;
    r !== null && (r.lanes |= t), Es(e.return, t, n);
  }
  function Zs(e, t, n, r, l) {
    var i = e.memoizedState;
    i === null ? e.memoizedState = { isBackwards: t, rendering: null, renderingStartTime: 0, last: r, tail: n, tailMode: l } : (i.isBackwards = t, i.rendering = null, i.renderingStartTime = 0, i.last = r, i.tail = n, i.tailMode = l);
  }
  function Ru(e, t, n) {
    var r = t.pendingProps, l = r.revealOrder, i = r.tail;
    if (pt(e, t, r.children, n), r = We.current, (r & 2) !== 0) r = r & 1 | 2, t.flags |= 128;
    else {
      if (e !== null && (e.flags & 128) !== 0) e: for (e = t.child; e !== null; ) {
        if (e.tag === 13) e.memoizedState !== null && Mu(e, n, t);
        else if (e.tag === 19) Mu(e, n, t);
        else if (e.child !== null) {
          e.child.return = e, e = e.child;
          continue;
        }
        if (e === t) break e;
        for (; e.sibling === null; ) {
          if (e.return === null || e.return === t) break e;
          e = e.return;
        }
        e.sibling.return = e.return, e = e.sibling;
      }
      r &= 1;
    }
    if (Ie(We, r), (t.mode & 1) === 0) t.memoizedState = null;
    else switch (l) {
      case "forwards":
        for (n = t.child, l = null; n !== null; ) e = n.alternate, e !== null && ii(e) === null && (l = n), n = n.sibling;
        n = l, n === null ? (l = t.child, t.child = null) : (l = n.sibling, n.sibling = null), Zs(t, !1, l, n, i);
        break;
      case "backwards":
        for (n = null, l = t.child, t.child = null; l !== null; ) {
          if (e = l.alternate, e !== null && ii(e) === null) {
            t.child = l;
            break;
          }
          e = l.sibling, l.sibling = n, n = l, l = e;
        }
        Zs(t, !0, n, null, i);
        break;
      case "together":
        Zs(t, !1, null, null, void 0);
        break;
      default:
        t.memoizedState = null;
    }
    return t.child;
  }
  function pi(e, t) {
    (t.mode & 1) === 0 && e !== null && (e.alternate = null, t.alternate = null, t.flags |= 2);
  }
  function wn(e, t, n) {
    if (e !== null && (t.dependencies = e.dependencies), bn |= t.lanes, (n & t.childLanes) === 0) return null;
    if (e !== null && t.child !== e.child) throw Error(u(153));
    if (t.child !== null) {
      for (e = t.child, n = Bn(e, e.pendingProps), t.child = n, n.return = t; e.sibling !== null; ) e = e.sibling, n = n.sibling = Bn(e, e.pendingProps), n.return = t;
      n.sibling = null;
    }
    return t.child;
  }
  function ef(e, t, n) {
    switch (t.tag) {
      case 3:
        Cu(t), Sr();
        break;
      case 5:
        Ha(t);
        break;
      case 1:
        kt(t.type) && Gl(t);
        break;
      case 4:
        Rs(t, t.stateNode.containerInfo);
        break;
      case 10:
        var r = t.type._context, l = t.memoizedProps.value;
        Ie(ti, r._currentValue), r._currentValue = l;
        break;
      case 13:
        if (r = t.memoizedState, r !== null)
          return r.dehydrated !== null ? (Ie(We, We.current & 1), t.flags |= 128, null) : (n & t.child.childLanes) !== 0 ? _u(e, t, n) : (Ie(We, We.current & 1), e = wn(e, t, n), e !== null ? e.sibling : null);
        Ie(We, We.current & 1);
        break;
      case 19:
        if (r = (n & t.childLanes) !== 0, (e.flags & 128) !== 0) {
          if (r) return Ru(e, t, n);
          t.flags |= 128;
        }
        if (l = t.memoizedState, l !== null && (l.rendering = null, l.tail = null, l.lastEffect = null), Ie(We, We.current), r) break;
        return null;
      case 22:
      case 23:
        return t.lanes = 0, Su(e, t, n);
    }
    return wn(e, t, n);
  }
  var Pu, qs, Lu, Tu;
  Pu = function(e, t) {
    for (var n = t.child; n !== null; ) {
      if (n.tag === 5 || n.tag === 6) e.appendChild(n.stateNode);
      else if (n.tag !== 4 && n.child !== null) {
        n.child.return = n, n = n.child;
        continue;
      }
      if (n === t) break;
      for (; n.sibling === null; ) {
        if (n.return === null || n.return === t) return;
        n = n.return;
      }
      n.sibling.return = n.return, n = n.sibling;
    }
  }, qs = function() {
  }, Lu = function(e, t, n, r) {
    var l = e.memoizedProps;
    if (l !== r) {
      e = t.stateNode, qn(nn.current);
      var i = null;
      switch (n) {
        case "input":
          l = Ge(e, l), r = Ge(e, r), i = [];
          break;
        case "select":
          l = O({}, l, { value: void 0 }), r = O({}, r, { value: void 0 }), i = [];
          break;
        case "textarea":
          l = Et(e, l), r = Et(e, r), i = [];
          break;
        default:
          typeof l.onClick != "function" && typeof r.onClick == "function" && (e.onclick = Kl);
      }
      cn(n, r);
      var a;
      n = null;
      for (k in l) if (!r.hasOwnProperty(k) && l.hasOwnProperty(k) && l[k] != null) if (k === "style") {
        var f = l[k];
        for (a in f) f.hasOwnProperty(a) && (n || (n = {}), n[a] = "");
      } else k !== "dangerouslySetInnerHTML" && k !== "children" && k !== "suppressContentEditableWarning" && k !== "suppressHydrationWarning" && k !== "autoFocus" && (S.hasOwnProperty(k) ? i || (i = []) : (i = i || []).push(k, null));
      for (k in r) {
        var p = r[k];
        if (f = l != null ? l[k] : void 0, r.hasOwnProperty(k) && p !== f && (p != null || f != null)) if (k === "style") if (f) {
          for (a in f) !f.hasOwnProperty(a) || p && p.hasOwnProperty(a) || (n || (n = {}), n[a] = "");
          for (a in p) p.hasOwnProperty(a) && f[a] !== p[a] && (n || (n = {}), n[a] = p[a]);
        } else n || (i || (i = []), i.push(
          k,
          n
        )), n = p;
        else k === "dangerouslySetInnerHTML" ? (p = p ? p.__html : void 0, f = f ? f.__html : void 0, p != null && f !== p && (i = i || []).push(k, p)) : k === "children" ? typeof p != "string" && typeof p != "number" || (i = i || []).push(k, "" + p) : k !== "suppressContentEditableWarning" && k !== "suppressHydrationWarning" && (S.hasOwnProperty(k) ? (p != null && k === "onScroll" && Fe("scroll", e), i || f === p || (i = [])) : (i = i || []).push(k, p));
      }
      n && (i = i || []).push("style", n);
      var k = i;
      (t.updateQueue = k) && (t.flags |= 4);
    }
  }, Tu = function(e, t, n, r) {
    n !== r && (t.flags |= 4);
  };
  function ml(e, t) {
    if (!Be) switch (e.tailMode) {
      case "hidden":
        t = e.tail;
        for (var n = null; t !== null; ) t.alternate !== null && (n = t), t = t.sibling;
        n === null ? e.tail = null : n.sibling = null;
        break;
      case "collapsed":
        n = e.tail;
        for (var r = null; n !== null; ) n.alternate !== null && (r = n), n = n.sibling;
        r === null ? t || e.tail === null ? e.tail = null : e.tail.sibling = null : r.sibling = null;
    }
  }
  function ct(e) {
    var t = e.alternate !== null && e.alternate.child === e.child, n = 0, r = 0;
    if (t) for (var l = e.child; l !== null; ) n |= l.lanes | l.childLanes, r |= l.subtreeFlags & 14680064, r |= l.flags & 14680064, l.return = e, l = l.sibling;
    else for (l = e.child; l !== null; ) n |= l.lanes | l.childLanes, r |= l.subtreeFlags, r |= l.flags, l.return = e, l = l.sibling;
    return e.subtreeFlags |= r, e.childLanes = n, t;
  }
  function tf(e, t, n) {
    var r = t.pendingProps;
    switch (ws(t), t.tag) {
      case 2:
      case 16:
      case 15:
      case 0:
      case 11:
      case 7:
      case 8:
      case 12:
      case 9:
      case 14:
        return ct(t), null;
      case 1:
        return kt(t.type) && Xl(), ct(t), null;
      case 3:
        return r = t.stateNode, Er(), $e(xt), $e(at), Ts(), r.pendingContext && (r.context = r.pendingContext, r.pendingContext = null), (e === null || e.child === null) && (bl(t) ? t.flags |= 4 : e === null || e.memoizedState.isDehydrated && (t.flags & 256) === 0 || (t.flags |= 1024, Qt !== null && (ao(Qt), Qt = null))), qs(e, t), ct(t), null;
      case 5:
        Ps(t);
        var l = qn(cl.current);
        if (n = t.type, e !== null && t.stateNode != null) Lu(e, t, n, r, l), e.ref !== t.ref && (t.flags |= 512, t.flags |= 2097152);
        else {
          if (!r) {
            if (t.stateNode === null) throw Error(u(166));
            return ct(t), null;
          }
          if (e = qn(nn.current), bl(t)) {
            r = t.stateNode, n = t.type;
            var i = t.memoizedProps;
            switch (r[tn] = t, r[il] = i, e = (t.mode & 1) !== 0, n) {
              case "dialog":
                Fe("cancel", r), Fe("close", r);
                break;
              case "iframe":
              case "object":
              case "embed":
                Fe("load", r);
                break;
              case "video":
              case "audio":
                for (l = 0; l < nl.length; l++) Fe(nl[l], r);
                break;
              case "source":
                Fe("error", r);
                break;
              case "img":
              case "image":
              case "link":
                Fe(
                  "error",
                  r
                ), Fe("load", r);
                break;
              case "details":
                Fe("toggle", r);
                break;
              case "input":
                Pe(r, i), Fe("invalid", r);
                break;
              case "select":
                r._wrapperState = { wasMultiple: !!i.multiple }, Fe("invalid", r);
                break;
              case "textarea":
                $t(r, i), Fe("invalid", r);
            }
            cn(n, i), l = null;
            for (var a in i) if (i.hasOwnProperty(a)) {
              var f = i[a];
              a === "children" ? typeof f == "string" ? r.textContent !== f && (i.suppressHydrationWarning !== !0 && Ql(r.textContent, f, e), l = ["children", f]) : typeof f == "number" && r.textContent !== "" + f && (i.suppressHydrationWarning !== !0 && Ql(
                r.textContent,
                f,
                e
              ), l = ["children", "" + f]) : S.hasOwnProperty(a) && f != null && a === "onScroll" && Fe("scroll", r);
            }
            switch (n) {
              case "input":
                he(r), rt(r, i, !0);
                break;
              case "textarea":
                he(r), on(r);
                break;
              case "select":
              case "option":
                break;
              default:
                typeof i.onClick == "function" && (r.onclick = Kl);
            }
            r = l, t.updateQueue = r, r !== null && (t.flags |= 4);
          } else {
            a = l.nodeType === 9 ? l : l.ownerDocument, e === "http://www.w3.org/1999/xhtml" && (e = vt(n)), e === "http://www.w3.org/1999/xhtml" ? n === "script" ? (e = a.createElement("div"), e.innerHTML = "<script><\/script>", e = e.removeChild(e.firstChild)) : typeof r.is == "string" ? e = a.createElement(n, { is: r.is }) : (e = a.createElement(n), n === "select" && (a = e, r.multiple ? a.multiple = !0 : r.size && (a.size = r.size))) : e = a.createElementNS(e, n), e[tn] = t, e[il] = r, Pu(e, t, !1, !1), t.stateNode = e;
            e: {
              switch (a = dn(n, r), n) {
                case "dialog":
                  Fe("cancel", e), Fe("close", e), l = r;
                  break;
                case "iframe":
                case "object":
                case "embed":
                  Fe("load", e), l = r;
                  break;
                case "video":
                case "audio":
                  for (l = 0; l < nl.length; l++) Fe(nl[l], e);
                  l = r;
                  break;
                case "source":
                  Fe("error", e), l = r;
                  break;
                case "img":
                case "image":
                case "link":
                  Fe(
                    "error",
                    e
                  ), Fe("load", e), l = r;
                  break;
                case "details":
                  Fe("toggle", e), l = r;
                  break;
                case "input":
                  Pe(e, r), l = Ge(e, r), Fe("invalid", e);
                  break;
                case "option":
                  l = r;
                  break;
                case "select":
                  e._wrapperState = { wasMultiple: !!r.multiple }, l = O({}, r, { value: void 0 }), Fe("invalid", e);
                  break;
                case "textarea":
                  $t(e, r), l = Et(e, r), Fe("invalid", e);
                  break;
                default:
                  l = r;
              }
              cn(n, l), f = l;
              for (i in f) if (f.hasOwnProperty(i)) {
                var p = f[i];
                i === "style" ? un(e, p) : i === "dangerouslySetInnerHTML" ? (p = p ? p.__html : void 0, p != null && kn(e, p)) : i === "children" ? typeof p == "string" ? (n !== "textarea" || p !== "") && lt(e, p) : typeof p == "number" && lt(e, "" + p) : i !== "suppressContentEditableWarning" && i !== "suppressHydrationWarning" && i !== "autoFocus" && (S.hasOwnProperty(i) ? p != null && i === "onScroll" && Fe("scroll", e) : p != null && Me(e, i, p, a));
              }
              switch (n) {
                case "input":
                  he(e), rt(e, r, !1);
                  break;
                case "textarea":
                  he(e), on(e);
                  break;
                case "option":
                  r.value != null && e.setAttribute("value", "" + le(r.value));
                  break;
                case "select":
                  e.multiple = !!r.multiple, i = r.value, i != null ? mt(e, !!r.multiple, i, !1) : r.defaultValue != null && mt(
                    e,
                    !!r.multiple,
                    r.defaultValue,
                    !0
                  );
                  break;
                default:
                  typeof l.onClick == "function" && (e.onclick = Kl);
              }
              switch (n) {
                case "button":
                case "input":
                case "select":
                case "textarea":
                  r = !!r.autoFocus;
                  break e;
                case "img":
                  r = !0;
                  break e;
                default:
                  r = !1;
              }
            }
            r && (t.flags |= 4);
          }
          t.ref !== null && (t.flags |= 512, t.flags |= 2097152);
        }
        return ct(t), null;
      case 6:
        if (e && t.stateNode != null) Tu(e, t, e.memoizedProps, r);
        else {
          if (typeof r != "string" && t.stateNode === null) throw Error(u(166));
          if (n = qn(cl.current), qn(nn.current), bl(t)) {
            if (r = t.stateNode, n = t.memoizedProps, r[tn] = t, (i = r.nodeValue !== n) && (e = Rt, e !== null)) switch (e.tag) {
              case 3:
                Ql(r.nodeValue, n, (e.mode & 1) !== 0);
                break;
              case 5:
                e.memoizedProps.suppressHydrationWarning !== !0 && Ql(r.nodeValue, n, (e.mode & 1) !== 0);
            }
            i && (t.flags |= 4);
          } else r = (n.nodeType === 9 ? n : n.ownerDocument).createTextNode(r), r[tn] = t, t.stateNode = r;
        }
        return ct(t), null;
      case 13:
        if ($e(We), r = t.memoizedState, e === null || e.memoizedState !== null && e.memoizedState.dehydrated !== null) {
          if (Be && Pt !== null && (t.mode & 1) !== 0 && (t.flags & 128) === 0) Oa(), Sr(), t.flags |= 98560, i = !1;
          else if (i = bl(t), r !== null && r.dehydrated !== null) {
            if (e === null) {
              if (!i) throw Error(u(318));
              if (i = t.memoizedState, i = i !== null ? i.dehydrated : null, !i) throw Error(u(317));
              i[tn] = t;
            } else Sr(), (t.flags & 128) === 0 && (t.memoizedState = null), t.flags |= 4;
            ct(t), i = !1;
          } else Qt !== null && (ao(Qt), Qt = null), i = !0;
          if (!i) return t.flags & 65536 ? t : null;
        }
        return (t.flags & 128) !== 0 ? (t.lanes = n, t) : (r = r !== null, r !== (e !== null && e.memoizedState !== null) && r && (t.child.flags |= 8192, (t.mode & 1) !== 0 && (e === null || (We.current & 1) !== 0 ? qe === 0 && (qe = 3) : fo())), t.updateQueue !== null && (t.flags |= 4), ct(t), null);
      case 4:
        return Er(), qs(e, t), e === null && rl(t.stateNode.containerInfo), ct(t), null;
      case 10:
        return Cs(t.type._context), ct(t), null;
      case 17:
        return kt(t.type) && Xl(), ct(t), null;
      case 19:
        if ($e(We), i = t.memoizedState, i === null) return ct(t), null;
        if (r = (t.flags & 128) !== 0, a = i.rendering, a === null) if (r) ml(i, !1);
        else {
          if (qe !== 0 || e !== null && (e.flags & 128) !== 0) for (e = t.child; e !== null; ) {
            if (a = ii(e), a !== null) {
              for (t.flags |= 128, ml(i, !1), r = a.updateQueue, r !== null && (t.updateQueue = r, t.flags |= 4), t.subtreeFlags = 0, r = n, n = t.child; n !== null; ) i = n, e = r, i.flags &= 14680066, a = i.alternate, a === null ? (i.childLanes = 0, i.lanes = e, i.child = null, i.subtreeFlags = 0, i.memoizedProps = null, i.memoizedState = null, i.updateQueue = null, i.dependencies = null, i.stateNode = null) : (i.childLanes = a.childLanes, i.lanes = a.lanes, i.child = a.child, i.subtreeFlags = 0, i.deletions = null, i.memoizedProps = a.memoizedProps, i.memoizedState = a.memoizedState, i.updateQueue = a.updateQueue, i.type = a.type, e = a.dependencies, i.dependencies = e === null ? null : { lanes: e.lanes, firstContext: e.firstContext }), n = n.sibling;
              return Ie(We, We.current & 1 | 2), t.child;
            }
            e = e.sibling;
          }
          i.tail !== null && Ke() > Pr && (t.flags |= 128, r = !0, ml(i, !1), t.lanes = 4194304);
        }
        else {
          if (!r) if (e = ii(a), e !== null) {
            if (t.flags |= 128, r = !0, n = e.updateQueue, n !== null && (t.updateQueue = n, t.flags |= 4), ml(i, !0), i.tail === null && i.tailMode === "hidden" && !a.alternate && !Be) return ct(t), null;
          } else 2 * Ke() - i.renderingStartTime > Pr && n !== 1073741824 && (t.flags |= 128, r = !0, ml(i, !1), t.lanes = 4194304);
          i.isBackwards ? (a.sibling = t.child, t.child = a) : (n = i.last, n !== null ? n.sibling = a : t.child = a, i.last = a);
        }
        return i.tail !== null ? (t = i.tail, i.rendering = t, i.tail = t.sibling, i.renderingStartTime = Ke(), t.sibling = null, n = We.current, Ie(We, r ? n & 1 | 2 : n & 1), t) : (ct(t), null);
      case 22:
      case 23:
        return co(), r = t.memoizedState !== null, e !== null && e.memoizedState !== null !== r && (t.flags |= 8192), r && (t.mode & 1) !== 0 ? (Lt & 1073741824) !== 0 && (ct(t), t.subtreeFlags & 6 && (t.flags |= 8192)) : ct(t), null;
      case 24:
        return null;
      case 25:
        return null;
    }
    throw Error(u(156, t.tag));
  }
  function nf(e, t) {
    switch (ws(t), t.tag) {
      case 1:
        return kt(t.type) && Xl(), e = t.flags, e & 65536 ? (t.flags = e & -65537 | 128, t) : null;
      case 3:
        return Er(), $e(xt), $e(at), Ts(), e = t.flags, (e & 65536) !== 0 && (e & 128) === 0 ? (t.flags = e & -65537 | 128, t) : null;
      case 5:
        return Ps(t), null;
      case 13:
        if ($e(We), e = t.memoizedState, e !== null && e.dehydrated !== null) {
          if (t.alternate === null) throw Error(u(340));
          Sr();
        }
        return e = t.flags, e & 65536 ? (t.flags = e & -65537 | 128, t) : null;
      case 19:
        return $e(We), null;
      case 4:
        return Er(), null;
      case 10:
        return Cs(t.type._context), null;
      case 22:
      case 23:
        return co(), null;
      case 24:
        return null;
      default:
        return null;
    }
  }
  var hi = !1, dt = !1, rf = typeof WeakSet == "function" ? WeakSet : Set, W = null;
  function Mr(e, t) {
    var n = e.ref;
    if (n !== null) if (typeof n == "function") try {
      n(null);
    } catch (r) {
      Qe(e, t, r);
    }
    else n.current = null;
  }
  function Js(e, t, n) {
    try {
      n();
    } catch (r) {
      Qe(e, t, r);
    }
  }
  var zu = !1;
  function lf(e, t) {
    if (cs = Al, e = da(), ns(e)) {
      if ("selectionStart" in e) var n = { start: e.selectionStart, end: e.selectionEnd };
      else e: {
        n = (n = e.ownerDocument) && n.defaultView || window;
        var r = n.getSelection && n.getSelection();
        if (r && r.rangeCount !== 0) {
          n = r.anchorNode;
          var l = r.anchorOffset, i = r.focusNode;
          r = r.focusOffset;
          try {
            n.nodeType, i.nodeType;
          } catch {
            n = null;
            break e;
          }
          var a = 0, f = -1, p = -1, k = 0, _ = 0, M = e, E = null;
          t: for (; ; ) {
            for (var $; M !== n || l !== 0 && M.nodeType !== 3 || (f = a + l), M !== i || r !== 0 && M.nodeType !== 3 || (p = a + r), M.nodeType === 3 && (a += M.nodeValue.length), ($ = M.firstChild) !== null; )
              E = M, M = $;
            for (; ; ) {
              if (M === e) break t;
              if (E === n && ++k === l && (f = a), E === i && ++_ === r && (p = a), ($ = M.nextSibling) !== null) break;
              M = E, E = M.parentNode;
            }
            M = $;
          }
          n = f === -1 || p === -1 ? null : { start: f, end: p };
        } else n = null;
      }
      n = n || { start: 0, end: 0 };
    } else n = null;
    for (ds = { focusedElem: e, selectionRange: n }, Al = !1, W = t; W !== null; ) if (t = W, e = t.child, (t.subtreeFlags & 1028) !== 0 && e !== null) e.return = t, W = e;
    else for (; W !== null; ) {
      t = W;
      try {
        var K = t.alternate;
        if ((t.flags & 1024) !== 0) switch (t.tag) {
          case 0:
          case 11:
          case 15:
            break;
          case 1:
            if (K !== null) {
              var X = K.memoizedProps, Ye = K.memoizedState, v = t.stateNode, m = v.getSnapshotBeforeUpdate(t.elementType === t.type ? X : Kt(t.type, X), Ye);
              v.__reactInternalSnapshotBeforeUpdate = m;
            }
            break;
          case 3:
            var g = t.stateNode.containerInfo;
            g.nodeType === 1 ? g.textContent = "" : g.nodeType === 9 && g.documentElement && g.removeChild(g.documentElement);
            break;
          case 5:
          case 6:
          case 4:
          case 17:
            break;
          default:
            throw Error(u(163));
        }
      } catch (L) {
        Qe(t, t.return, L);
      }
      if (e = t.sibling, e !== null) {
        e.return = t.return, W = e;
        break;
      }
      W = t.return;
    }
    return K = zu, zu = !1, K;
  }
  function vl(e, t, n) {
    var r = t.updateQueue;
    if (r = r !== null ? r.lastEffect : null, r !== null) {
      var l = r = r.next;
      do {
        if ((l.tag & e) === e) {
          var i = l.destroy;
          l.destroy = void 0, i !== void 0 && Js(t, n, i);
        }
        l = l.next;
      } while (l !== r);
    }
  }
  function mi(e, t) {
    if (t = t.updateQueue, t = t !== null ? t.lastEffect : null, t !== null) {
      var n = t = t.next;
      do {
        if ((n.tag & e) === e) {
          var r = n.create;
          n.destroy = r();
        }
        n = n.next;
      } while (n !== t);
    }
  }
  function bs(e) {
    var t = e.ref;
    if (t !== null) {
      var n = e.stateNode;
      switch (e.tag) {
        case 5:
          e = n;
          break;
        default:
          e = n;
      }
      typeof t == "function" ? t(e) : t.current = e;
    }
  }
  function Au(e) {
    var t = e.alternate;
    t !== null && (e.alternate = null, Au(t)), e.child = null, e.deletions = null, e.sibling = null, e.tag === 5 && (t = e.stateNode, t !== null && (delete t[tn], delete t[il], delete t[ms], delete t[Ud], delete t[Bd])), e.stateNode = null, e.return = null, e.dependencies = null, e.memoizedProps = null, e.memoizedState = null, e.pendingProps = null, e.stateNode = null, e.updateQueue = null;
  }
  function Ou(e) {
    return e.tag === 5 || e.tag === 3 || e.tag === 4;
  }
  function Du(e) {
    e: for (; ; ) {
      for (; e.sibling === null; ) {
        if (e.return === null || Ou(e.return)) return null;
        e = e.return;
      }
      for (e.sibling.return = e.return, e = e.sibling; e.tag !== 5 && e.tag !== 6 && e.tag !== 18; ) {
        if (e.flags & 2 || e.child === null || e.tag === 4) continue e;
        e.child.return = e, e = e.child;
      }
      if (!(e.flags & 2)) return e.stateNode;
    }
  }
  function eo(e, t, n) {
    var r = e.tag;
    if (r === 5 || r === 6) e = e.stateNode, t ? n.nodeType === 8 ? n.parentNode.insertBefore(e, t) : n.insertBefore(e, t) : (n.nodeType === 8 ? (t = n.parentNode, t.insertBefore(e, n)) : (t = n, t.appendChild(e)), n = n._reactRootContainer, n != null || t.onclick !== null || (t.onclick = Kl));
    else if (r !== 4 && (e = e.child, e !== null)) for (eo(e, t, n), e = e.sibling; e !== null; ) eo(e, t, n), e = e.sibling;
  }
  function to(e, t, n) {
    var r = e.tag;
    if (r === 5 || r === 6) e = e.stateNode, t ? n.insertBefore(e, t) : n.appendChild(e);
    else if (r !== 4 && (e = e.child, e !== null)) for (to(e, t, n), e = e.sibling; e !== null; ) to(e, t, n), e = e.sibling;
  }
  var st = null, Yt = !1;
  function Dn(e, t, n) {
    for (n = n.child; n !== null; ) Iu(e, t, n), n = n.sibling;
  }
  function Iu(e, t, n) {
    if (en && typeof en.onCommitFiberUnmount == "function") try {
      en.onCommitFiberUnmount(Ml, n);
    } catch {
    }
    switch (n.tag) {
      case 5:
        dt || Mr(n, t);
      case 6:
        var r = st, l = Yt;
        st = null, Dn(e, t, n), st = r, Yt = l, st !== null && (Yt ? (e = st, n = n.stateNode, e.nodeType === 8 ? e.parentNode.removeChild(n) : e.removeChild(n)) : st.removeChild(n.stateNode));
        break;
      case 18:
        st !== null && (Yt ? (e = st, n = n.stateNode, e.nodeType === 8 ? hs(e.parentNode, n) : e.nodeType === 1 && hs(e, n), Xr(e)) : hs(st, n.stateNode));
        break;
      case 4:
        r = st, l = Yt, st = n.stateNode.containerInfo, Yt = !0, Dn(e, t, n), st = r, Yt = l;
        break;
      case 0:
      case 11:
      case 14:
      case 15:
        if (!dt && (r = n.updateQueue, r !== null && (r = r.lastEffect, r !== null))) {
          l = r = r.next;
          do {
            var i = l, a = i.destroy;
            i = i.tag, a !== void 0 && ((i & 2) !== 0 || (i & 4) !== 0) && Js(n, t, a), l = l.next;
          } while (l !== r);
        }
        Dn(e, t, n);
        break;
      case 1:
        if (!dt && (Mr(n, t), r = n.stateNode, typeof r.componentWillUnmount == "function")) try {
          r.props = n.memoizedProps, r.state = n.memoizedState, r.componentWillUnmount();
        } catch (f) {
          Qe(n, t, f);
        }
        Dn(e, t, n);
        break;
      case 21:
        Dn(e, t, n);
        break;
      case 22:
        n.mode & 1 ? (dt = (r = dt) || n.memoizedState !== null, Dn(e, t, n), dt = r) : Dn(e, t, n);
        break;
      default:
        Dn(e, t, n);
    }
  }
  function Fu(e) {
    var t = e.updateQueue;
    if (t !== null) {
      e.updateQueue = null;
      var n = e.stateNode;
      n === null && (n = e.stateNode = new rf()), t.forEach(function(r) {
        var l = hf.bind(null, e, r);
        n.has(r) || (n.add(r), r.then(l, l));
      });
    }
  }
  function Xt(e, t) {
    var n = t.deletions;
    if (n !== null) for (var r = 0; r < n.length; r++) {
      var l = n[r];
      try {
        var i = e, a = t, f = a;
        e: for (; f !== null; ) {
          switch (f.tag) {
            case 5:
              st = f.stateNode, Yt = !1;
              break e;
            case 3:
              st = f.stateNode.containerInfo, Yt = !0;
              break e;
            case 4:
              st = f.stateNode.containerInfo, Yt = !0;
              break e;
          }
          f = f.return;
        }
        if (st === null) throw Error(u(160));
        Iu(i, a, l), st = null, Yt = !1;
        var p = l.alternate;
        p !== null && (p.return = null), l.return = null;
      } catch (k) {
        Qe(l, t, k);
      }
    }
    if (t.subtreeFlags & 12854) for (t = t.child; t !== null; ) $u(t, e), t = t.sibling;
  }
  function $u(e, t) {
    var n = e.alternate, r = e.flags;
    switch (e.tag) {
      case 0:
      case 11:
      case 14:
      case 15:
        if (Xt(t, e), ln(e), r & 4) {
          try {
            vl(3, e, e.return), mi(3, e);
          } catch (X) {
            Qe(e, e.return, X);
          }
          try {
            vl(5, e, e.return);
          } catch (X) {
            Qe(e, e.return, X);
          }
        }
        break;
      case 1:
        Xt(t, e), ln(e), r & 512 && n !== null && Mr(n, n.return);
        break;
      case 5:
        if (Xt(t, e), ln(e), r & 512 && n !== null && Mr(n, n.return), e.flags & 32) {
          var l = e.stateNode;
          try {
            lt(l, "");
          } catch (X) {
            Qe(e, e.return, X);
          }
        }
        if (r & 4 && (l = e.stateNode, l != null)) {
          var i = e.memoizedProps, a = n !== null ? n.memoizedProps : i, f = e.type, p = e.updateQueue;
          if (e.updateQueue = null, p !== null) try {
            f === "input" && i.type === "radio" && i.name != null && sn(l, i), dn(f, a);
            var k = dn(f, i);
            for (a = 0; a < p.length; a += 2) {
              var _ = p[a], M = p[a + 1];
              _ === "style" ? un(l, M) : _ === "dangerouslySetInnerHTML" ? kn(l, M) : _ === "children" ? lt(l, M) : Me(l, _, M, k);
            }
            switch (f) {
              case "input":
                Oe(l, i);
                break;
              case "textarea":
                Ut(l, i);
                break;
              case "select":
                var E = l._wrapperState.wasMultiple;
                l._wrapperState.wasMultiple = !!i.multiple;
                var $ = i.value;
                $ != null ? mt(l, !!i.multiple, $, !1) : E !== !!i.multiple && (i.defaultValue != null ? mt(
                  l,
                  !!i.multiple,
                  i.defaultValue,
                  !0
                ) : mt(l, !!i.multiple, i.multiple ? [] : "", !1));
            }
            l[il] = i;
          } catch (X) {
            Qe(e, e.return, X);
          }
        }
        break;
      case 6:
        if (Xt(t, e), ln(e), r & 4) {
          if (e.stateNode === null) throw Error(u(162));
          l = e.stateNode, i = e.memoizedProps;
          try {
            l.nodeValue = i;
          } catch (X) {
            Qe(e, e.return, X);
          }
        }
        break;
      case 3:
        if (Xt(t, e), ln(e), r & 4 && n !== null && n.memoizedState.isDehydrated) try {
          Xr(t.containerInfo);
        } catch (X) {
          Qe(e, e.return, X);
        }
        break;
      case 4:
        Xt(t, e), ln(e);
        break;
      case 13:
        Xt(t, e), ln(e), l = e.child, l.flags & 8192 && (i = l.memoizedState !== null, l.stateNode.isHidden = i, !i || l.alternate !== null && l.alternate.memoizedState !== null || (lo = Ke())), r & 4 && Fu(e);
        break;
      case 22:
        if (_ = n !== null && n.memoizedState !== null, e.mode & 1 ? (dt = (k = dt) || _, Xt(t, e), dt = k) : Xt(t, e), ln(e), r & 8192) {
          if (k = e.memoizedState !== null, (e.stateNode.isHidden = k) && !_ && (e.mode & 1) !== 0) for (W = e, _ = e.child; _ !== null; ) {
            for (M = W = _; W !== null; ) {
              switch (E = W, $ = E.child, E.tag) {
                case 0:
                case 11:
                case 14:
                case 15:
                  vl(4, E, E.return);
                  break;
                case 1:
                  Mr(E, E.return);
                  var K = E.stateNode;
                  if (typeof K.componentWillUnmount == "function") {
                    r = E, n = E.return;
                    try {
                      t = r, K.props = t.memoizedProps, K.state = t.memoizedState, K.componentWillUnmount();
                    } catch (X) {
                      Qe(r, n, X);
                    }
                  }
                  break;
                case 5:
                  Mr(E, E.return);
                  break;
                case 22:
                  if (E.memoizedState !== null) {
                    Wu(M);
                    continue;
                  }
              }
              $ !== null ? ($.return = E, W = $) : Wu(M);
            }
            _ = _.sibling;
          }
          e: for (_ = null, M = e; ; ) {
            if (M.tag === 5) {
              if (_ === null) {
                _ = M;
                try {
                  l = M.stateNode, k ? (i = l.style, typeof i.setProperty == "function" ? i.setProperty("display", "none", "important") : i.display = "none") : (f = M.stateNode, p = M.memoizedProps.style, a = p != null && p.hasOwnProperty("display") ? p.display : null, f.style.display = Ir("display", a));
                } catch (X) {
                  Qe(e, e.return, X);
                }
              }
            } else if (M.tag === 6) {
              if (_ === null) try {
                M.stateNode.nodeValue = k ? "" : M.memoizedProps;
              } catch (X) {
                Qe(e, e.return, X);
              }
            } else if ((M.tag !== 22 && M.tag !== 23 || M.memoizedState === null || M === e) && M.child !== null) {
              M.child.return = M, M = M.child;
              continue;
            }
            if (M === e) break e;
            for (; M.sibling === null; ) {
              if (M.return === null || M.return === e) break e;
              _ === M && (_ = null), M = M.return;
            }
            _ === M && (_ = null), M.sibling.return = M.return, M = M.sibling;
          }
        }
        break;
      case 19:
        Xt(t, e), ln(e), r & 4 && Fu(e);
        break;
      case 21:
        break;
      default:
        Xt(
          t,
          e
        ), ln(e);
    }
  }
  function ln(e) {
    var t = e.flags;
    if (t & 2) {
      try {
        e: {
          for (var n = e.return; n !== null; ) {
            if (Ou(n)) {
              var r = n;
              break e;
            }
            n = n.return;
          }
          throw Error(u(160));
        }
        switch (r.tag) {
          case 5:
            var l = r.stateNode;
            r.flags & 32 && (lt(l, ""), r.flags &= -33);
            var i = Du(e);
            to(e, i, l);
            break;
          case 3:
          case 4:
            var a = r.stateNode.containerInfo, f = Du(e);
            eo(e, f, a);
            break;
          default:
            throw Error(u(161));
        }
      } catch (p) {
        Qe(e, e.return, p);
      }
      e.flags &= -3;
    }
    t & 4096 && (e.flags &= -4097);
  }
  function sf(e, t, n) {
    W = e, Uu(e);
  }
  function Uu(e, t, n) {
    for (var r = (e.mode & 1) !== 0; W !== null; ) {
      var l = W, i = l.child;
      if (l.tag === 22 && r) {
        var a = l.memoizedState !== null || hi;
        if (!a) {
          var f = l.alternate, p = f !== null && f.memoizedState !== null || dt;
          f = hi;
          var k = dt;
          if (hi = a, (dt = p) && !k) for (W = l; W !== null; ) a = W, p = a.child, a.tag === 22 && a.memoizedState !== null ? Hu(l) : p !== null ? (p.return = a, W = p) : Hu(l);
          for (; i !== null; ) W = i, Uu(i), i = i.sibling;
          W = l, hi = f, dt = k;
        }
        Bu(e);
      } else (l.subtreeFlags & 8772) !== 0 && i !== null ? (i.return = l, W = i) : Bu(e);
    }
  }
  function Bu(e) {
    for (; W !== null; ) {
      var t = W;
      if ((t.flags & 8772) !== 0) {
        var n = t.alternate;
        try {
          if ((t.flags & 8772) !== 0) switch (t.tag) {
            case 0:
            case 11:
            case 15:
              dt || mi(5, t);
              break;
            case 1:
              var r = t.stateNode;
              if (t.flags & 4 && !dt) if (n === null) r.componentDidMount();
              else {
                var l = t.elementType === t.type ? n.memoizedProps : Kt(t.type, n.memoizedProps);
                r.componentDidUpdate(l, n.memoizedState, r.__reactInternalSnapshotBeforeUpdate);
              }
              var i = t.updateQueue;
              i !== null && Wa(t, i, r);
              break;
            case 3:
              var a = t.updateQueue;
              if (a !== null) {
                if (n = null, t.child !== null) switch (t.child.tag) {
                  case 5:
                    n = t.child.stateNode;
                    break;
                  case 1:
                    n = t.child.stateNode;
                }
                Wa(t, a, n);
              }
              break;
            case 5:
              var f = t.stateNode;
              if (n === null && t.flags & 4) {
                n = f;
                var p = t.memoizedProps;
                switch (t.type) {
                  case "button":
                  case "input":
                  case "select":
                  case "textarea":
                    p.autoFocus && n.focus();
                    break;
                  case "img":
                    p.src && (n.src = p.src);
                }
              }
              break;
            case 6:
              break;
            case 4:
              break;
            case 12:
              break;
            case 13:
              if (t.memoizedState === null) {
                var k = t.alternate;
                if (k !== null) {
                  var _ = k.memoizedState;
                  if (_ !== null) {
                    var M = _.dehydrated;
                    M !== null && Xr(M);
                  }
                }
              }
              break;
            case 19:
            case 17:
            case 21:
            case 22:
            case 23:
            case 25:
              break;
            default:
              throw Error(u(163));
          }
          dt || t.flags & 512 && bs(t);
        } catch (E) {
          Qe(t, t.return, E);
        }
      }
      if (t === e) {
        W = null;
        break;
      }
      if (n = t.sibling, n !== null) {
        n.return = t.return, W = n;
        break;
      }
      W = t.return;
    }
  }
  function Wu(e) {
    for (; W !== null; ) {
      var t = W;
      if (t === e) {
        W = null;
        break;
      }
      var n = t.sibling;
      if (n !== null) {
        n.return = t.return, W = n;
        break;
      }
      W = t.return;
    }
  }
  function Hu(e) {
    for (; W !== null; ) {
      var t = W;
      try {
        switch (t.tag) {
          case 0:
          case 11:
          case 15:
            var n = t.return;
            try {
              mi(4, t);
            } catch (p) {
              Qe(t, n, p);
            }
            break;
          case 1:
            var r = t.stateNode;
            if (typeof r.componentDidMount == "function") {
              var l = t.return;
              try {
                r.componentDidMount();
              } catch (p) {
                Qe(t, l, p);
              }
            }
            var i = t.return;
            try {
              bs(t);
            } catch (p) {
              Qe(t, i, p);
            }
            break;
          case 5:
            var a = t.return;
            try {
              bs(t);
            } catch (p) {
              Qe(t, a, p);
            }
        }
      } catch (p) {
        Qe(t, t.return, p);
      }
      if (t === e) {
        W = null;
        break;
      }
      var f = t.sibling;
      if (f !== null) {
        f.return = t.return, W = f;
        break;
      }
      W = t.return;
    }
  }
  var of = Math.ceil, vi = ne.ReactCurrentDispatcher, no = ne.ReactCurrentOwner, Dt = ne.ReactCurrentBatchConfig, je = 0, et = null, Xe = null, ot = 0, Lt = 0, Rr = Ln(0), qe = 0, yl = null, bn = 0, yi = 0, ro = 0, gl = null, jt = null, lo = 0, Pr = 1 / 0, xn = null, gi = !1, io = null, In = null, wi = !1, Fn = null, xi = 0, wl = 0, so = null, ki = -1, Si = 0;
  function ht() {
    return (je & 6) !== 0 ? Ke() : ki !== -1 ? ki : ki = Ke();
  }
  function $n(e) {
    return (e.mode & 1) === 0 ? 1 : (je & 2) !== 0 && ot !== 0 ? ot & -ot : Hd.transition !== null ? (Si === 0 && (Si = Do()), Si) : (e = Te, e !== 0 || (e = window.event, e = e === void 0 ? 16 : Qo(e.type)), e);
  }
  function Gt(e, t, n, r) {
    if (50 < wl) throw wl = 0, so = null, Error(u(185));
    Hr(e, n, r), ((je & 2) === 0 || e !== et) && (e === et && ((je & 2) === 0 && (yi |= n), qe === 4 && Un(e, ot)), Nt(e, r), n === 1 && je === 0 && (t.mode & 1) === 0 && (Pr = Ke() + 500, Zl && zn()));
  }
  function Nt(e, t) {
    var n = e.callbackNode;
    Hc(e, t);
    var r = Ll(e, e === et ? ot : 0);
    if (r === 0) n !== null && Le(n), e.callbackNode = null, e.callbackPriority = 0;
    else if (t = r & -r, e.callbackPriority !== t) {
      if (n != null && Le(n), t === 1) e.tag === 0 ? Wd(Qu.bind(null, e)) : Pa(Qu.bind(null, e)), Fd(function() {
        (je & 6) === 0 && zn();
      }), n = null;
      else {
        switch (Io(r)) {
          case 1:
            n = $i;
            break;
          case 4:
            n = Ao;
            break;
          case 16:
            n = _l;
            break;
          case 536870912:
            n = Oo;
            break;
          default:
            n = _l;
        }
        n = bu(n, Vu.bind(null, e));
      }
      e.callbackPriority = t, e.callbackNode = n;
    }
  }
  function Vu(e, t) {
    if (ki = -1, Si = 0, (je & 6) !== 0) throw Error(u(327));
    var n = e.callbackNode;
    if (Lr() && e.callbackNode !== n) return null;
    var r = Ll(e, e === et ? ot : 0);
    if (r === 0) return null;
    if ((r & 30) !== 0 || (r & e.expiredLanes) !== 0 || t) t = ji(e, r);
    else {
      t = r;
      var l = je;
      je |= 2;
      var i = Yu();
      (et !== e || ot !== t) && (xn = null, Pr = Ke() + 500, tr(e, t));
      do
        try {
          cf();
          break;
        } catch (f) {
          Ku(e, f);
        }
      while (!0);
      Ns(), vi.current = i, je = l, Xe !== null ? t = 0 : (et = null, ot = 0, t = qe);
    }
    if (t !== 0) {
      if (t === 2 && (l = Ui(e), l !== 0 && (r = l, t = oo(e, l))), t === 1) throw n = yl, tr(e, 0), Un(e, r), Nt(e, Ke()), n;
      if (t === 6) Un(e, r);
      else {
        if (l = e.current.alternate, (r & 30) === 0 && !af(l) && (t = ji(e, r), t === 2 && (i = Ui(e), i !== 0 && (r = i, t = oo(e, i))), t === 1)) throw n = yl, tr(e, 0), Un(e, r), Nt(e, Ke()), n;
        switch (e.finishedWork = l, e.finishedLanes = r, t) {
          case 0:
          case 1:
            throw Error(u(345));
          case 2:
            nr(e, jt, xn);
            break;
          case 3:
            if (Un(e, r), (r & 130023424) === r && (t = lo + 500 - Ke(), 10 < t)) {
              if (Ll(e, 0) !== 0) break;
              if (l = e.suspendedLanes, (l & r) !== r) {
                ht(), e.pingedLanes |= e.suspendedLanes & l;
                break;
              }
              e.timeoutHandle = ps(nr.bind(null, e, jt, xn), t);
              break;
            }
            nr(e, jt, xn);
            break;
          case 4:
            if (Un(e, r), (r & 4194240) === r) break;
            for (t = e.eventTimes, l = -1; 0 < r; ) {
              var a = 31 - Ht(r);
              i = 1 << a, a = t[a], a > l && (l = a), r &= ~i;
            }
            if (r = l, r = Ke() - r, r = (120 > r ? 120 : 480 > r ? 480 : 1080 > r ? 1080 : 1920 > r ? 1920 : 3e3 > r ? 3e3 : 4320 > r ? 4320 : 1960 * of(r / 1960)) - r, 10 < r) {
              e.timeoutHandle = ps(nr.bind(null, e, jt, xn), r);
              break;
            }
            nr(e, jt, xn);
            break;
          case 5:
            nr(e, jt, xn);
            break;
          default:
            throw Error(u(329));
        }
      }
    }
    return Nt(e, Ke()), e.callbackNode === n ? Vu.bind(null, e) : null;
  }
  function oo(e, t) {
    var n = gl;
    return e.current.memoizedState.isDehydrated && (tr(e, t).flags |= 256), e = ji(e, t), e !== 2 && (t = jt, jt = n, t !== null && ao(t)), e;
  }
  function ao(e) {
    jt === null ? jt = e : jt.push.apply(jt, e);
  }
  function af(e) {
    for (var t = e; ; ) {
      if (t.flags & 16384) {
        var n = t.updateQueue;
        if (n !== null && (n = n.stores, n !== null)) for (var r = 0; r < n.length; r++) {
          var l = n[r], i = l.getSnapshot;
          l = l.value;
          try {
            if (!Vt(i(), l)) return !1;
          } catch {
            return !1;
          }
        }
      }
      if (n = t.child, t.subtreeFlags & 16384 && n !== null) n.return = t, t = n;
      else {
        if (t === e) break;
        for (; t.sibling === null; ) {
          if (t.return === null || t.return === e) return !0;
          t = t.return;
        }
        t.sibling.return = t.return, t = t.sibling;
      }
    }
    return !0;
  }
  function Un(e, t) {
    for (t &= ~ro, t &= ~yi, e.suspendedLanes |= t, e.pingedLanes &= ~t, e = e.expirationTimes; 0 < t; ) {
      var n = 31 - Ht(t), r = 1 << n;
      e[n] = -1, t &= ~r;
    }
  }
  function Qu(e) {
    if ((je & 6) !== 0) throw Error(u(327));
    Lr();
    var t = Ll(e, 0);
    if ((t & 1) === 0) return Nt(e, Ke()), null;
    var n = ji(e, t);
    if (e.tag !== 0 && n === 2) {
      var r = Ui(e);
      r !== 0 && (t = r, n = oo(e, r));
    }
    if (n === 1) throw n = yl, tr(e, 0), Un(e, t), Nt(e, Ke()), n;
    if (n === 6) throw Error(u(345));
    return e.finishedWork = e.current.alternate, e.finishedLanes = t, nr(e, jt, xn), Nt(e, Ke()), null;
  }
  function uo(e, t) {
    var n = je;
    je |= 1;
    try {
      return e(t);
    } finally {
      je = n, je === 0 && (Pr = Ke() + 500, Zl && zn());
    }
  }
  function er(e) {
    Fn !== null && Fn.tag === 0 && (je & 6) === 0 && Lr();
    var t = je;
    je |= 1;
    var n = Dt.transition, r = Te;
    try {
      if (Dt.transition = null, Te = 1, e) return e();
    } finally {
      Te = r, Dt.transition = n, je = t, (je & 6) === 0 && zn();
    }
  }
  function co() {
    Lt = Rr.current, $e(Rr);
  }
  function tr(e, t) {
    e.finishedWork = null, e.finishedLanes = 0;
    var n = e.timeoutHandle;
    if (n !== -1 && (e.timeoutHandle = -1, Id(n)), Xe !== null) for (n = Xe.return; n !== null; ) {
      var r = n;
      switch (ws(r), r.tag) {
        case 1:
          r = r.type.childContextTypes, r != null && Xl();
          break;
        case 3:
          Er(), $e(xt), $e(at), Ts();
          break;
        case 5:
          Ps(r);
          break;
        case 4:
          Er();
          break;
        case 13:
          $e(We);
          break;
        case 19:
          $e(We);
          break;
        case 10:
          Cs(r.type._context);
          break;
        case 22:
        case 23:
          co();
      }
      n = n.return;
    }
    if (et = e, Xe = e = Bn(e.current, null), ot = Lt = t, qe = 0, yl = null, ro = yi = bn = 0, jt = gl = null, Zn !== null) {
      for (t = 0; t < Zn.length; t++) if (n = Zn[t], r = n.interleaved, r !== null) {
        n.interleaved = null;
        var l = r.next, i = n.pending;
        if (i !== null) {
          var a = i.next;
          i.next = l, r.next = a;
        }
        n.pending = r;
      }
      Zn = null;
    }
    return e;
  }
  function Ku(e, t) {
    do {
      var n = Xe;
      try {
        if (Ns(), si.current = ci, oi) {
          for (var r = He.memoizedState; r !== null; ) {
            var l = r.queue;
            l !== null && (l.pending = null), r = r.next;
          }
          oi = !1;
        }
        if (Jn = 0, be = Ze = He = null, dl = !1, fl = 0, no.current = null, n === null || n.return === null) {
          qe = 1, yl = t, Xe = null;
          break;
        }
        e: {
          var i = e, a = n.return, f = n, p = t;
          if (t = ot, f.flags |= 32768, p !== null && typeof p == "object" && typeof p.then == "function") {
            var k = p, _ = f, M = _.tag;
            if ((_.mode & 1) === 0 && (M === 0 || M === 11 || M === 15)) {
              var E = _.alternate;
              E ? (_.updateQueue = E.updateQueue, _.memoizedState = E.memoizedState, _.lanes = E.lanes) : (_.updateQueue = null, _.memoizedState = null);
            }
            var $ = yu(a);
            if ($ !== null) {
              $.flags &= -257, gu($, a, f, i, t), $.mode & 1 && vu(i, k, t), t = $, p = k;
              var K = t.updateQueue;
              if (K === null) {
                var X = /* @__PURE__ */ new Set();
                X.add(p), t.updateQueue = X;
              } else K.add(p);
              break e;
            } else {
              if ((t & 1) === 0) {
                vu(i, k, t), fo();
                break e;
              }
              p = Error(u(426));
            }
          } else if (Be && f.mode & 1) {
            var Ye = yu(a);
            if (Ye !== null) {
              (Ye.flags & 65536) === 0 && (Ye.flags |= 256), gu(Ye, a, f, i, t), Ss(_r(p, f));
              break e;
            }
          }
          i = p = _r(p, f), qe !== 4 && (qe = 2), gl === null ? gl = [i] : gl.push(i), i = a;
          do {
            switch (i.tag) {
              case 3:
                i.flags |= 65536, t &= -t, i.lanes |= t;
                var v = hu(i, p, t);
                Ba(i, v);
                break e;
              case 1:
                f = p;
                var m = i.type, g = i.stateNode;
                if ((i.flags & 128) === 0 && (typeof m.getDerivedStateFromError == "function" || g !== null && typeof g.componentDidCatch == "function" && (In === null || !In.has(g)))) {
                  i.flags |= 65536, t &= -t, i.lanes |= t;
                  var L = mu(i, f, t);
                  Ba(i, L);
                  break e;
                }
            }
            i = i.return;
          } while (i !== null);
        }
        Gu(n);
      } catch (q) {
        t = q, Xe === n && n !== null && (Xe = n = n.return);
        continue;
      }
      break;
    } while (!0);
  }
  function Yu() {
    var e = vi.current;
    return vi.current = ci, e === null ? ci : e;
  }
  function fo() {
    (qe === 0 || qe === 3 || qe === 2) && (qe = 4), et === null || (bn & 268435455) === 0 && (yi & 268435455) === 0 || Un(et, ot);
  }
  function ji(e, t) {
    var n = je;
    je |= 2;
    var r = Yu();
    (et !== e || ot !== t) && (xn = null, tr(e, t));
    do
      try {
        uf();
        break;
      } catch (l) {
        Ku(e, l);
      }
    while (!0);
    if (Ns(), je = n, vi.current = r, Xe !== null) throw Error(u(261));
    return et = null, ot = 0, qe;
  }
  function uf() {
    for (; Xe !== null; ) Xu(Xe);
  }
  function cf() {
    for (; Xe !== null && !wt(); ) Xu(Xe);
  }
  function Xu(e) {
    var t = Ju(e.alternate, e, Lt);
    e.memoizedProps = e.pendingProps, t === null ? Gu(e) : Xe = t, no.current = null;
  }
  function Gu(e) {
    var t = e;
    do {
      var n = t.alternate;
      if (e = t.return, (t.flags & 32768) === 0) {
        if (n = tf(n, t, Lt), n !== null) {
          Xe = n;
          return;
        }
      } else {
        if (n = nf(n, t), n !== null) {
          n.flags &= 32767, Xe = n;
          return;
        }
        if (e !== null) e.flags |= 32768, e.subtreeFlags = 0, e.deletions = null;
        else {
          qe = 6, Xe = null;
          return;
        }
      }
      if (t = t.sibling, t !== null) {
        Xe = t;
        return;
      }
      Xe = t = e;
    } while (t !== null);
    qe === 0 && (qe = 5);
  }
  function nr(e, t, n) {
    var r = Te, l = Dt.transition;
    try {
      Dt.transition = null, Te = 1, df(e, t, n, r);
    } finally {
      Dt.transition = l, Te = r;
    }
    return null;
  }
  function df(e, t, n, r) {
    do
      Lr();
    while (Fn !== null);
    if ((je & 6) !== 0) throw Error(u(327));
    n = e.finishedWork;
    var l = e.finishedLanes;
    if (n === null) return null;
    if (e.finishedWork = null, e.finishedLanes = 0, n === e.current) throw Error(u(177));
    e.callbackNode = null, e.callbackPriority = 0;
    var i = n.lanes | n.childLanes;
    if (Vc(e, i), e === et && (Xe = et = null, ot = 0), (n.subtreeFlags & 2064) === 0 && (n.flags & 2064) === 0 || wi || (wi = !0, bu(_l, function() {
      return Lr(), null;
    })), i = (n.flags & 15990) !== 0, (n.subtreeFlags & 15990) !== 0 || i) {
      i = Dt.transition, Dt.transition = null;
      var a = Te;
      Te = 1;
      var f = je;
      je |= 4, no.current = null, lf(e, n), $u(n, e), Pd(ds), Al = !!cs, ds = cs = null, e.current = n, sf(n), fn(), je = f, Te = a, Dt.transition = i;
    } else e.current = n;
    if (wi && (wi = !1, Fn = e, xi = l), i = e.pendingLanes, i === 0 && (In = null), Fc(n.stateNode), Nt(e, Ke()), t !== null) for (r = e.onRecoverableError, n = 0; n < t.length; n++) l = t[n], r(l.value, { componentStack: l.stack, digest: l.digest });
    if (gi) throw gi = !1, e = io, io = null, e;
    return (xi & 1) !== 0 && e.tag !== 0 && Lr(), i = e.pendingLanes, (i & 1) !== 0 ? e === so ? wl++ : (wl = 0, so = e) : wl = 0, zn(), null;
  }
  function Lr() {
    if (Fn !== null) {
      var e = Io(xi), t = Dt.transition, n = Te;
      try {
        if (Dt.transition = null, Te = 16 > e ? 16 : e, Fn === null) var r = !1;
        else {
          if (e = Fn, Fn = null, xi = 0, (je & 6) !== 0) throw Error(u(331));
          var l = je;
          for (je |= 4, W = e.current; W !== null; ) {
            var i = W, a = i.child;
            if ((W.flags & 16) !== 0) {
              var f = i.deletions;
              if (f !== null) {
                for (var p = 0; p < f.length; p++) {
                  var k = f[p];
                  for (W = k; W !== null; ) {
                    var _ = W;
                    switch (_.tag) {
                      case 0:
                      case 11:
                      case 15:
                        vl(8, _, i);
                    }
                    var M = _.child;
                    if (M !== null) M.return = _, W = M;
                    else for (; W !== null; ) {
                      _ = W;
                      var E = _.sibling, $ = _.return;
                      if (Au(_), _ === k) {
                        W = null;
                        break;
                      }
                      if (E !== null) {
                        E.return = $, W = E;
                        break;
                      }
                      W = $;
                    }
                  }
                }
                var K = i.alternate;
                if (K !== null) {
                  var X = K.child;
                  if (X !== null) {
                    K.child = null;
                    do {
                      var Ye = X.sibling;
                      X.sibling = null, X = Ye;
                    } while (X !== null);
                  }
                }
                W = i;
              }
            }
            if ((i.subtreeFlags & 2064) !== 0 && a !== null) a.return = i, W = a;
            else e: for (; W !== null; ) {
              if (i = W, (i.flags & 2048) !== 0) switch (i.tag) {
                case 0:
                case 11:
                case 15:
                  vl(9, i, i.return);
              }
              var v = i.sibling;
              if (v !== null) {
                v.return = i.return, W = v;
                break e;
              }
              W = i.return;
            }
          }
          var m = e.current;
          for (W = m; W !== null; ) {
            a = W;
            var g = a.child;
            if ((a.subtreeFlags & 2064) !== 0 && g !== null) g.return = a, W = g;
            else e: for (a = m; W !== null; ) {
              if (f = W, (f.flags & 2048) !== 0) try {
                switch (f.tag) {
                  case 0:
                  case 11:
                  case 15:
                    mi(9, f);
                }
              } catch (q) {
                Qe(f, f.return, q);
              }
              if (f === a) {
                W = null;
                break e;
              }
              var L = f.sibling;
              if (L !== null) {
                L.return = f.return, W = L;
                break e;
              }
              W = f.return;
            }
          }
          if (je = l, zn(), en && typeof en.onPostCommitFiberRoot == "function") try {
            en.onPostCommitFiberRoot(Ml, e);
          } catch {
          }
          r = !0;
        }
        return r;
      } finally {
        Te = n, Dt.transition = t;
      }
    }
    return !1;
  }
  function Zu(e, t, n) {
    t = _r(n, t), t = hu(e, t, 1), e = On(e, t, 1), t = ht(), e !== null && (Hr(e, 1, t), Nt(e, t));
  }
  function Qe(e, t, n) {
    if (e.tag === 3) Zu(e, e, n);
    else for (; t !== null; ) {
      if (t.tag === 3) {
        Zu(t, e, n);
        break;
      } else if (t.tag === 1) {
        var r = t.stateNode;
        if (typeof t.type.getDerivedStateFromError == "function" || typeof r.componentDidCatch == "function" && (In === null || !In.has(r))) {
          e = _r(n, e), e = mu(t, e, 1), t = On(t, e, 1), e = ht(), t !== null && (Hr(t, 1, e), Nt(t, e));
          break;
        }
      }
      t = t.return;
    }
  }
  function ff(e, t, n) {
    var r = e.pingCache;
    r !== null && r.delete(t), t = ht(), e.pingedLanes |= e.suspendedLanes & n, et === e && (ot & n) === n && (qe === 4 || qe === 3 && (ot & 130023424) === ot && 500 > Ke() - lo ? tr(e, 0) : ro |= n), Nt(e, t);
  }
  function qu(e, t) {
    t === 0 && ((e.mode & 1) === 0 ? t = 1 : (t = Pl, Pl <<= 1, (Pl & 130023424) === 0 && (Pl = 4194304)));
    var n = ht();
    e = yn(e, t), e !== null && (Hr(e, t, n), Nt(e, n));
  }
  function pf(e) {
    var t = e.memoizedState, n = 0;
    t !== null && (n = t.retryLane), qu(e, n);
  }
  function hf(e, t) {
    var n = 0;
    switch (e.tag) {
      case 13:
        var r = e.stateNode, l = e.memoizedState;
        l !== null && (n = l.retryLane);
        break;
      case 19:
        r = e.stateNode;
        break;
      default:
        throw Error(u(314));
    }
    r !== null && r.delete(t), qu(e, n);
  }
  var Ju;
  Ju = function(e, t, n) {
    if (e !== null) if (e.memoizedProps !== t.pendingProps || xt.current) St = !0;
    else {
      if ((e.lanes & n) === 0 && (t.flags & 128) === 0) return St = !1, ef(e, t, n);
      St = (e.flags & 131072) !== 0;
    }
    else St = !1, Be && (t.flags & 1048576) !== 0 && La(t, Jl, t.index);
    switch (t.lanes = 0, t.tag) {
      case 2:
        var r = t.type;
        pi(e, t), e = t.pendingProps;
        var l = wr(t, at.current);
        Cr(t, n), l = Os(null, t, r, e, l, n);
        var i = Ds();
        return t.flags |= 1, typeof l == "object" && l !== null && typeof l.render == "function" && l.$$typeof === void 0 ? (t.tag = 1, t.memoizedState = null, t.updateQueue = null, kt(r) ? (i = !0, Gl(t)) : i = !1, t.memoizedState = l.state !== null && l.state !== void 0 ? l.state : null, Ms(t), l.updater = di, t.stateNode = l, l._reactInternals = t, Ws(t, r, e, n), t = Ks(null, t, r, !0, i, n)) : (t.tag = 0, Be && i && gs(t), pt(null, t, l, n), t = t.child), t;
      case 16:
        r = t.elementType;
        e: {
          switch (pi(e, t), e = t.pendingProps, l = r._init, r = l(r._payload), t.type = r, l = t.tag = vf(r), e = Kt(r, e), l) {
            case 0:
              t = Qs(null, t, r, e, n);
              break e;
            case 1:
              t = Nu(null, t, r, e, n);
              break e;
            case 11:
              t = wu(null, t, r, e, n);
              break e;
            case 14:
              t = xu(null, t, r, Kt(r.type, e), n);
              break e;
          }
          throw Error(u(
            306,
            r,
            ""
          ));
        }
        return t;
      case 0:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), Qs(e, t, r, l, n);
      case 1:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), Nu(e, t, r, l, n);
      case 3:
        e: {
          if (Cu(t), e === null) throw Error(u(387));
          r = t.pendingProps, i = t.memoizedState, l = i.element, Ua(e, t), li(t, r, null, n);
          var a = t.memoizedState;
          if (r = a.element, i.isDehydrated) if (i = { element: r, isDehydrated: !1, cache: a.cache, pendingSuspenseBoundaries: a.pendingSuspenseBoundaries, transitions: a.transitions }, t.updateQueue.baseState = i, t.memoizedState = i, t.flags & 256) {
            l = _r(Error(u(423)), t), t = Eu(e, t, r, n, l);
            break e;
          } else if (r !== l) {
            l = _r(Error(u(424)), t), t = Eu(e, t, r, n, l);
            break e;
          } else for (Pt = Pn(t.stateNode.containerInfo.firstChild), Rt = t, Be = !0, Qt = null, n = Fa(t, null, r, n), t.child = n; n; ) n.flags = n.flags & -3 | 4096, n = n.sibling;
          else {
            if (Sr(), r === l) {
              t = wn(e, t, n);
              break e;
            }
            pt(e, t, r, n);
          }
          t = t.child;
        }
        return t;
      case 5:
        return Ha(t), e === null && ks(t), r = t.type, l = t.pendingProps, i = e !== null ? e.memoizedProps : null, a = l.children, fs(r, l) ? a = null : i !== null && fs(r, i) && (t.flags |= 32), ju(e, t), pt(e, t, a, n), t.child;
      case 6:
        return e === null && ks(t), null;
      case 13:
        return _u(e, t, n);
      case 4:
        return Rs(t, t.stateNode.containerInfo), r = t.pendingProps, e === null ? t.child = jr(t, null, r, n) : pt(e, t, r, n), t.child;
      case 11:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), wu(e, t, r, l, n);
      case 7:
        return pt(e, t, t.pendingProps, n), t.child;
      case 8:
        return pt(e, t, t.pendingProps.children, n), t.child;
      case 12:
        return pt(e, t, t.pendingProps.children, n), t.child;
      case 10:
        e: {
          if (r = t.type._context, l = t.pendingProps, i = t.memoizedProps, a = l.value, Ie(ti, r._currentValue), r._currentValue = a, i !== null) if (Vt(i.value, a)) {
            if (i.children === l.children && !xt.current) {
              t = wn(e, t, n);
              break e;
            }
          } else for (i = t.child, i !== null && (i.return = t); i !== null; ) {
            var f = i.dependencies;
            if (f !== null) {
              a = i.child;
              for (var p = f.firstContext; p !== null; ) {
                if (p.context === r) {
                  if (i.tag === 1) {
                    p = gn(-1, n & -n), p.tag = 2;
                    var k = i.updateQueue;
                    if (k !== null) {
                      k = k.shared;
                      var _ = k.pending;
                      _ === null ? p.next = p : (p.next = _.next, _.next = p), k.pending = p;
                    }
                  }
                  i.lanes |= n, p = i.alternate, p !== null && (p.lanes |= n), Es(
                    i.return,
                    n,
                    t
                  ), f.lanes |= n;
                  break;
                }
                p = p.next;
              }
            } else if (i.tag === 10) a = i.type === t.type ? null : i.child;
            else if (i.tag === 18) {
              if (a = i.return, a === null) throw Error(u(341));
              a.lanes |= n, f = a.alternate, f !== null && (f.lanes |= n), Es(a, n, t), a = i.sibling;
            } else a = i.child;
            if (a !== null) a.return = i;
            else for (a = i; a !== null; ) {
              if (a === t) {
                a = null;
                break;
              }
              if (i = a.sibling, i !== null) {
                i.return = a.return, a = i;
                break;
              }
              a = a.return;
            }
            i = a;
          }
          pt(e, t, l.children, n), t = t.child;
        }
        return t;
      case 9:
        return l = t.type, r = t.pendingProps.children, Cr(t, n), l = At(l), r = r(l), t.flags |= 1, pt(e, t, r, n), t.child;
      case 14:
        return r = t.type, l = Kt(r, t.pendingProps), l = Kt(r.type, l), xu(e, t, r, l, n);
      case 15:
        return ku(e, t, t.type, t.pendingProps, n);
      case 17:
        return r = t.type, l = t.pendingProps, l = t.elementType === r ? l : Kt(r, l), pi(e, t), t.tag = 1, kt(r) ? (e = !0, Gl(t)) : e = !1, Cr(t, n), fu(t, r, l), Ws(t, r, l, n), Ks(null, t, r, !0, e, n);
      case 19:
        return Ru(e, t, n);
      case 22:
        return Su(e, t, n);
    }
    throw Error(u(156, t.tag));
  };
  function bu(e, t) {
    return Br(e, t);
  }
  function mf(e, t, n, r) {
    this.tag = e, this.key = n, this.sibling = this.child = this.return = this.stateNode = this.type = this.elementType = null, this.index = 0, this.ref = null, this.pendingProps = t, this.dependencies = this.memoizedState = this.updateQueue = this.memoizedProps = null, this.mode = r, this.subtreeFlags = this.flags = 0, this.deletions = null, this.childLanes = this.lanes = 0, this.alternate = null;
  }
  function It(e, t, n, r) {
    return new mf(e, t, n, r);
  }
  function po(e) {
    return e = e.prototype, !(!e || !e.isReactComponent);
  }
  function vf(e) {
    if (typeof e == "function") return po(e) ? 1 : 0;
    if (e != null) {
      if (e = e.$$typeof, e === Ce) return 11;
      if (e === Re) return 14;
    }
    return 2;
  }
  function Bn(e, t) {
    var n = e.alternate;
    return n === null ? (n = It(e.tag, t, e.key, e.mode), n.elementType = e.elementType, n.type = e.type, n.stateNode = e.stateNode, n.alternate = e, e.alternate = n) : (n.pendingProps = t, n.type = e.type, n.flags = 0, n.subtreeFlags = 0, n.deletions = null), n.flags = e.flags & 14680064, n.childLanes = e.childLanes, n.lanes = e.lanes, n.child = e.child, n.memoizedProps = e.memoizedProps, n.memoizedState = e.memoizedState, n.updateQueue = e.updateQueue, t = e.dependencies, n.dependencies = t === null ? null : { lanes: t.lanes, firstContext: t.firstContext }, n.sibling = e.sibling, n.index = e.index, n.ref = e.ref, n;
  }
  function Ni(e, t, n, r, l, i) {
    var a = 2;
    if (r = e, typeof e == "function") po(e) && (a = 1);
    else if (typeof e == "string") a = 5;
    else e: switch (e) {
      case U:
        return rr(n.children, l, i, t);
      case C:
        a = 8, l |= 8;
        break;
      case ue:
        return e = It(12, n, t, l | 2), e.elementType = ue, e.lanes = i, e;
      case ve:
        return e = It(13, n, t, l), e.elementType = ve, e.lanes = i, e;
      case de:
        return e = It(19, n, t, l), e.elementType = de, e.lanes = i, e;
      case ae:
        return Ci(n, l, i, t);
      default:
        if (typeof e == "object" && e !== null) switch (e.$$typeof) {
          case J:
            a = 10;
            break e;
          case pe:
            a = 9;
            break e;
          case Ce:
            a = 11;
            break e;
          case Re:
            a = 14;
            break e;
          case Ee:
            a = 16, r = null;
            break e;
        }
        throw Error(u(130, e == null ? e : typeof e, ""));
    }
    return t = It(a, n, t, l), t.elementType = e, t.type = r, t.lanes = i, t;
  }
  function rr(e, t, n, r) {
    return e = It(7, e, r, t), e.lanes = n, e;
  }
  function Ci(e, t, n, r) {
    return e = It(22, e, r, t), e.elementType = ae, e.lanes = n, e.stateNode = { isHidden: !1 }, e;
  }
  function ho(e, t, n) {
    return e = It(6, e, null, t), e.lanes = n, e;
  }
  function mo(e, t, n) {
    return t = It(4, e.children !== null ? e.children : [], e.key, t), t.lanes = n, t.stateNode = { containerInfo: e.containerInfo, pendingChildren: null, implementation: e.implementation }, t;
  }
  function yf(e, t, n, r, l) {
    this.tag = t, this.containerInfo = e, this.finishedWork = this.pingCache = this.current = this.pendingChildren = null, this.timeoutHandle = -1, this.callbackNode = this.pendingContext = this.context = null, this.callbackPriority = 0, this.eventTimes = Bi(0), this.expirationTimes = Bi(-1), this.entangledLanes = this.finishedLanes = this.mutableReadLanes = this.expiredLanes = this.pingedLanes = this.suspendedLanes = this.pendingLanes = 0, this.entanglements = Bi(0), this.identifierPrefix = r, this.onRecoverableError = l, this.mutableSourceEagerHydrationData = null;
  }
  function vo(e, t, n, r, l, i, a, f, p) {
    return e = new yf(e, t, n, f, p), t === 1 ? (t = 1, i === !0 && (t |= 8)) : t = 0, i = It(3, null, null, t), e.current = i, i.stateNode = e, i.memoizedState = { element: r, isDehydrated: n, cache: null, transitions: null, pendingSuspenseBoundaries: null }, Ms(i), e;
  }
  function gf(e, t, n) {
    var r = 3 < arguments.length && arguments[3] !== void 0 ? arguments[3] : null;
    return { $$typeof: ge, key: r == null ? null : "" + r, children: e, containerInfo: t, implementation: n };
  }
  function ec(e) {
    if (!e) return Tn;
    e = e._reactInternals;
    e: {
      if (gt(e) !== e || e.tag !== 1) throw Error(u(170));
      var t = e;
      do {
        switch (t.tag) {
          case 3:
            t = t.stateNode.context;
            break e;
          case 1:
            if (kt(t.type)) {
              t = t.stateNode.__reactInternalMemoizedMergedChildContext;
              break e;
            }
        }
        t = t.return;
      } while (t !== null);
      throw Error(u(171));
    }
    if (e.tag === 1) {
      var n = e.type;
      if (kt(n)) return Ma(e, n, t);
    }
    return t;
  }
  function tc(e, t, n, r, l, i, a, f, p) {
    return e = vo(n, r, !0, e, l, i, a, f, p), e.context = ec(null), n = e.current, r = ht(), l = $n(n), i = gn(r, l), i.callback = t ?? null, On(n, i, l), e.current.lanes = l, Hr(e, l, r), Nt(e, r), e;
  }
  function Ei(e, t, n, r) {
    var l = t.current, i = ht(), a = $n(l);
    return n = ec(n), t.context === null ? t.context = n : t.pendingContext = n, t = gn(i, a), t.payload = { element: e }, r = r === void 0 ? null : r, r !== null && (t.callback = r), e = On(l, t, a), e !== null && (Gt(e, l, a, i), ri(e, l, a)), a;
  }
  function _i(e) {
    if (e = e.current, !e.child) return null;
    switch (e.child.tag) {
      case 5:
        return e.child.stateNode;
      default:
        return e.child.stateNode;
    }
  }
  function nc(e, t) {
    if (e = e.memoizedState, e !== null && e.dehydrated !== null) {
      var n = e.retryLane;
      e.retryLane = n !== 0 && n < t ? n : t;
    }
  }
  function yo(e, t) {
    nc(e, t), (e = e.alternate) && nc(e, t);
  }
  function wf() {
    return null;
  }
  var rc = typeof reportError == "function" ? reportError : function(e) {
    console.error(e);
  };
  function go(e) {
    this._internalRoot = e;
  }
  Mi.prototype.render = go.prototype.render = function(e) {
    var t = this._internalRoot;
    if (t === null) throw Error(u(409));
    Ei(e, t, null, null);
  }, Mi.prototype.unmount = go.prototype.unmount = function() {
    var e = this._internalRoot;
    if (e !== null) {
      this._internalRoot = null;
      var t = e.containerInfo;
      er(function() {
        Ei(null, e, null, null);
      }), t[pn] = null;
    }
  };
  function Mi(e) {
    this._internalRoot = e;
  }
  Mi.prototype.unstable_scheduleHydration = function(e) {
    if (e) {
      var t = Uo();
      e = { blockedOn: null, target: e, priority: t };
      for (var n = 0; n < _n.length && t !== 0 && t < _n[n].priority; n++) ;
      _n.splice(n, 0, e), n === 0 && Ho(e);
    }
  };
  function wo(e) {
    return !(!e || e.nodeType !== 1 && e.nodeType !== 9 && e.nodeType !== 11);
  }
  function Ri(e) {
    return !(!e || e.nodeType !== 1 && e.nodeType !== 9 && e.nodeType !== 11 && (e.nodeType !== 8 || e.nodeValue !== " react-mount-point-unstable "));
  }
  function lc() {
  }
  function xf(e, t, n, r, l) {
    if (l) {
      if (typeof r == "function") {
        var i = r;
        r = function() {
          var k = _i(a);
          i.call(k);
        };
      }
      var a = tc(t, r, e, 0, null, !1, !1, "", lc);
      return e._reactRootContainer = a, e[pn] = a.current, rl(e.nodeType === 8 ? e.parentNode : e), er(), a;
    }
    for (; l = e.lastChild; ) e.removeChild(l);
    if (typeof r == "function") {
      var f = r;
      r = function() {
        var k = _i(p);
        f.call(k);
      };
    }
    var p = vo(e, 0, !1, null, null, !1, !1, "", lc);
    return e._reactRootContainer = p, e[pn] = p.current, rl(e.nodeType === 8 ? e.parentNode : e), er(function() {
      Ei(t, p, n, r);
    }), p;
  }
  function Pi(e, t, n, r, l) {
    var i = n._reactRootContainer;
    if (i) {
      var a = i;
      if (typeof l == "function") {
        var f = l;
        l = function() {
          var p = _i(a);
          f.call(p);
        };
      }
      Ei(t, a, e, l);
    } else a = xf(n, t, e, l, r);
    return _i(a);
  }
  Fo = function(e) {
    switch (e.tag) {
      case 3:
        var t = e.stateNode;
        if (t.current.memoizedState.isDehydrated) {
          var n = Wr(t.pendingLanes);
          n !== 0 && (Wi(t, n | 1), Nt(t, Ke()), (je & 6) === 0 && (Pr = Ke() + 500, zn()));
        }
        break;
      case 13:
        er(function() {
          var r = yn(e, 1);
          if (r !== null) {
            var l = ht();
            Gt(r, e, 1, l);
          }
        }), yo(e, 1);
    }
  }, Hi = function(e) {
    if (e.tag === 13) {
      var t = yn(e, 134217728);
      if (t !== null) {
        var n = ht();
        Gt(t, e, 134217728, n);
      }
      yo(e, 134217728);
    }
  }, $o = function(e) {
    if (e.tag === 13) {
      var t = $n(e), n = yn(e, t);
      if (n !== null) {
        var r = ht();
        Gt(n, e, t, r);
      }
      yo(e, t);
    }
  }, Uo = function() {
    return Te;
  }, Bo = function(e, t) {
    var n = Te;
    try {
      return Te = e, t();
    } finally {
      Te = n;
    }
  }, Qn = function(e, t, n) {
    switch (t) {
      case "input":
        if (Oe(e, n), t = n.name, n.type === "radio" && t != null) {
          for (n = e; n.parentNode; ) n = n.parentNode;
          for (n = n.querySelectorAll("input[name=" + JSON.stringify("" + t) + '][type="radio"]'), t = 0; t < n.length; t++) {
            var r = n[t];
            if (r !== e && r.form === e.form) {
              var l = Yl(r);
              if (!l) throw Error(u(90));
              xe(r), Oe(r, l);
            }
          }
        }
        break;
      case "textarea":
        Ut(e, n);
        break;
      case "select":
        t = n.value, t != null && mt(e, !!n.multiple, t, !1);
    }
  }, Cl = uo, D = er;
  var kf = { usingClientEntryPoint: !1, Events: [sl, yr, Yl, Fr, Nl, uo] }, xl = { findFiberByHostInstance: Kn, bundleType: 0, version: "18.3.1", rendererPackageName: "react-dom" }, Sf = { bundleType: xl.bundleType, version: xl.version, rendererPackageName: xl.rendererPackageName, rendererConfig: xl.rendererConfig, overrideHookState: null, overrideHookStateDeletePath: null, overrideHookStateRenamePath: null, overrideProps: null, overridePropsDeletePath: null, overridePropsRenamePath: null, setErrorHandler: null, setSuspenseHandler: null, scheduleUpdate: null, currentDispatcherRef: ne.ReactCurrentDispatcher, findHostInstanceByFiber: function(e) {
    return e = $r(e), e === null ? null : e.stateNode;
  }, findFiberByHostInstance: xl.findFiberByHostInstance || wf, findHostInstancesForRefresh: null, scheduleRefresh: null, scheduleRoot: null, setRefreshHandler: null, getCurrentFiber: null, reconcilerVersion: "18.3.1-next-f1338f8080-20240426" };
  if (typeof __REACT_DEVTOOLS_GLOBAL_HOOK__ < "u") {
    var Li = __REACT_DEVTOOLS_GLOBAL_HOOK__;
    if (!Li.isDisabled && Li.supportsFiber) try {
      Ml = Li.inject(Sf), en = Li;
    } catch {
    }
  }
  return Ct.__SECRET_INTERNALS_DO_NOT_USE_OR_YOU_WILL_BE_FIRED = kf, Ct.createPortal = function(e, t) {
    var n = 2 < arguments.length && arguments[2] !== void 0 ? arguments[2] : null;
    if (!wo(t)) throw Error(u(200));
    return gf(e, t, null, n);
  }, Ct.createRoot = function(e, t) {
    if (!wo(e)) throw Error(u(299));
    var n = !1, r = "", l = rc;
    return t != null && (t.unstable_strictMode === !0 && (n = !0), t.identifierPrefix !== void 0 && (r = t.identifierPrefix), t.onRecoverableError !== void 0 && (l = t.onRecoverableError)), t = vo(e, 1, !1, null, null, n, !1, r, l), e[pn] = t.current, rl(e.nodeType === 8 ? e.parentNode : e), new go(t);
  }, Ct.findDOMNode = function(e) {
    if (e == null) return null;
    if (e.nodeType === 1) return e;
    var t = e._reactInternals;
    if (t === void 0)
      throw typeof e.render == "function" ? Error(u(188)) : (e = Object.keys(e).join(","), Error(u(268, e)));
    return e = $r(t), e = e === null ? null : e.stateNode, e;
  }, Ct.flushSync = function(e) {
    return er(e);
  }, Ct.hydrate = function(e, t, n) {
    if (!Ri(t)) throw Error(u(200));
    return Pi(null, e, t, !0, n);
  }, Ct.hydrateRoot = function(e, t, n) {
    if (!wo(e)) throw Error(u(405));
    var r = n != null && n.hydratedSources || null, l = !1, i = "", a = rc;
    if (n != null && (n.unstable_strictMode === !0 && (l = !0), n.identifierPrefix !== void 0 && (i = n.identifierPrefix), n.onRecoverableError !== void 0 && (a = n.onRecoverableError)), t = tc(t, null, e, 1, n ?? null, l, !1, i, a), e[pn] = t.current, rl(e), r) for (e = 0; e < r.length; e++) n = r[e], l = n._getVersion, l = l(n._source), t.mutableSourceEagerHydrationData == null ? t.mutableSourceEagerHydrationData = [n, l] : t.mutableSourceEagerHydrationData.push(
      n,
      l
    );
    return new Mi(t);
  }, Ct.render = function(e, t, n) {
    if (!Ri(t)) throw Error(u(200));
    return Pi(null, e, t, !1, n);
  }, Ct.unmountComponentAtNode = function(e) {
    if (!Ri(e)) throw Error(u(40));
    return e._reactRootContainer ? (er(function() {
      Pi(null, null, e, !1, function() {
        e._reactRootContainer = null, e[pn] = null;
      });
    }), !0) : !1;
  }, Ct.unstable_batchedUpdates = uo, Ct.unstable_renderSubtreeIntoContainer = function(e, t, n, r) {
    if (!Ri(n)) throw Error(u(200));
    if (e == null || e._reactInternals === void 0) throw Error(u(38));
    return Pi(e, t, n, !1, r);
  }, Ct.version = "18.3.1-next-f1338f8080-20240426", Ct;
}
var fc;
function Ec() {
  if (fc) return So.exports;
  fc = 1;
  function o() {
    if (!(typeof __REACT_DEVTOOLS_GLOBAL_HOOK__ > "u" || typeof __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE != "function"))
      try {
        __REACT_DEVTOOLS_GLOBAL_HOOK__.checkDCE(o);
      } catch (c) {
        console.error(c);
      }
  }
  return o(), So.exports = Lf(), So.exports;
}
var pc;
function Tf() {
  if (pc) return Ti;
  pc = 1;
  var o = Ec();
  return Ti.createRoot = o.createRoot, Ti.hydrateRoot = o.hydrateRoot, Ti;
}
var zf = Tf();
const Af = new URL(
  /* @vite-ignore */
  ["..", "..", "assets", "icons", ""].join("/"),
  import.meta.url
).href;
function Ve({ name: o, className: c = "", style: u }) {
  return /* @__PURE__ */ s.jsx("i", { className: `i ${c}`, style: { "--src": `url(${Af}${o}.svg)`, ...u } });
}
const _c = (o) => P.useMemo(() => Nf(o), [o]);
function Dr({ name: o, className: c }) {
  return /* @__PURE__ */ s.jsx("span", { className: c, dangerouslySetInnerHTML: { __html: _c(o) } });
}
function jl(o) {
  const [c, u] = P.useState(null);
  return [c ?? o, (S) => u((w) => S(w ?? o))];
}
var hc = Ec();
const Of = { cmd: "⌘", shift: "⇧", alt: "⌥", option: "⌥", ctrl: "⌃", enter: "↵", return: "↵", esc: "esc", tab: "⇥", up: "↑", down: "↓", left: "←", right: "→", backspace: "⌫" }, Df = (o) => o.split("+").map((c) => Of[c.trim().toLowerCase()] ?? c.trim().toUpperCase());
function If({ rows: o, at: c }) {
  return /* @__PURE__ */ s.jsx(s.Fragment, { children: o.map(
    (u) => u && /* @__PURE__ */ s.jsx("div", { className: "ss-keys", "data-show": u.show, "data-at": c, "aria-hidden": !0, children: u.caps.map((x, S) => /* @__PURE__ */ s.jsx("kbd", { className: "ss-key", "data-down": u.down, children: x }, S)) }, u.id)
  ) });
}
const Mc = { x: 0, y: 0, width: 0, height: 0 }, Rc = (o) => typeof o == "string" ? o : "at" in o ? o.at : null, Ff = (o, c) => (o == null ? void 0 : o.offsetWidth) && o.getBoundingClientRect().width / o.offsetWidth || c || 1;
function zo(o, c) {
  const u = o.getBoundingClientRect();
  return { left: u.left, top: u.top, scale: o.offsetWidth && u.width / o.offsetWidth || c || 1, borderX: o.clientLeft, borderY: o.clientTop };
}
function Sl(o, c, u, x = zo(o, u)) {
  const S = c.getBoundingClientRect(), { scale: w } = x;
  return { x: (S.left - x.left) / w - x.borderX, y: (S.top - x.top) / w - x.borderY, width: S.width / w, height: S.height / w };
}
function $f(o, c, u, x = zo(o, u)) {
  const S = Sl(o, c, u, x), w = getComputedStyle(c), T = w.transform, H = T && T !== "none" ? T.match(/^matrix\(([^)]+)\)$/) : null;
  if (!H) return S;
  const [A, I, V, ee, oe, B] = H[1].split(",").map(Number);
  if (I || V || oe || B || !A || !ee) return S;
  const R = S.width / A, Q = S.height / ee, [Y, Ne] = w.transformOrigin.split(" ").map(parseFloat);
  return { x: S.x - Y * (1 - A), y: S.y - Ne * (1 - ee), width: R, height: Q };
}
const Uf = (o) => {
  const c = getComputedStyle(o);
  return c.transform !== "none" || c.translate && c.translate !== "none" || c.scale && c.scale !== "none" || c.rotate && c.rotate !== "none";
};
function Bf(o, c) {
  let u = !0;
  for (let T = c; T && T !== o; T = T.parentElement) if (Uf(T)) {
    u = !1;
    break;
  }
  if (u) return Sl(o, c, 1);
  let x = 0, S = 0, w = c;
  for (; w && w !== o; ) {
    x += w.offsetLeft, S += w.offsetTop;
    const T = w.offsetParent;
    if (!T || !o.contains(T)) break;
    w = T, w !== o && (x += w.clientLeft - w.scrollLeft, S += w.clientTop - w.scrollTop);
  }
  return { x, y: S, width: c.offsetWidth, height: c.offsetHeight };
}
function mc(o, c) {
  const u = Object.keys(o);
  return u.length !== Object.keys(c).length ? !1 : u.every((x) => {
    const S = o[x], w = c[x];
    return w && Math.abs(S.x - w.x) < 0.5 && Math.abs(S.y - w.y) < 0.5 && Math.abs(S.width - w.width) < 0.5 && Math.abs(S.height - w.height) < 0.5;
  });
}
function Pc(o) {
  const c = o.parentElement;
  if (!(c != null && c.classList.contains("ss-scroller"))) return;
  const u = o.clientHeight, x = o.scrollHeight, S = x > u ? Math.max(24, u / x * u) : 0, w = x > u ? o.scrollTop / (x - u) * (u - S) : 0;
  c.style.setProperty("--ss-thumb-h", `${S}px`), c.style.setProperty("--ss-thumb-y", `${w}px`);
}
const Wf = {
  /** Moves inside a shot (push-in, pan, a long cursor trip): peak at about 40%, long soft tail. 1.4 to 2.7 s. */
  house: [0.65, 0, 0.1, 1],
  /** The outgoing half of a move that ends in a cut: accelerates into it. */
  through: [0.8, 0, 0.1, 1],
  /** The incoming half after a cut: arrives at speed, settles. 0.6 to 0.8 s (1.6 s for a big pull-out). */
  settle: [0.05, 0.85, 0.3, 1],
  /** A cursor arriving from off-frame, already moving. */
  enter: [0.1, 0.8, 0.3, 0.95],
  /** One long cursor trip across the frame. */
  trip: [0.78, 0, 0.17, 1],
  /** The kit's camera push-in (Camera). */
  camera: [0.45, 0, 0.1, 1]
};
function Hf(o) {
  const [c, u, x, S] = Wf[o], w = 3 * c, T = 3 * (x - c) - w, H = 1 - w - T, A = 3 * u, I = 3 * (S - u) - A, V = 1 - A - I, ee = (B) => ((H * B + T) * B + w) * B, oe = (B) => (3 * H * B + 2 * T) * B + w;
  return (B) => {
    if (B <= 0) return 0;
    if (B >= 1) return 1;
    let R = B;
    for (let Q = 0; Q < 8; Q++) {
      const Y = oe(R);
      if (Math.abs(Y) < 1e-6) break;
      const Ne = R - (ee(R) - B) / Y;
      if (Ne < 0 || Ne > 1) break;
      R = Ne;
    }
    if (Math.abs(ee(R) - B) > 1e-6) {
      let Q = 0, Y = 1;
      for (let Ne = 0; Ne < 40; Ne++)
        R = (Q + Y) / 2, ee(R) < B ? Q = R : Y = R;
    }
    return ((V * R + I) * R + A) * R;
  };
}
function Lc() {
  try {
    return !1;
  } catch {
    return !0;
  }
}
function Ar(o) {
  Lc() && console.warn(`[stageshow] ${o}`);
}
const Tr = (o, c, u) => Math.min(u, Math.max(c, o)), Ai = (o) => o < 0.5 ? 4 * o * o * o : 1 - Math.pow(-2 * o + 2, 3) / 2, Vf = (o) => {
  const c = Math.sin(o * 12.9898) * 43758.5453;
  return c - Math.floor(c);
}, vc = (o) => {
  o && window.setTimeout(() => o.removeAttribute("data-touching"), 240);
};
class zr extends Error {
}
function Qf(o, c) {
  const { rootRef: u, cursorRef: x, pos: S, hovered: w, kindRef: T, keysRef: H, dragging: A, autoUsed: I, autoRef: V, scaleRef: ee, speed: oe, layout: B, cursor: R, resolve: Q, place: Y, remeasure: Ne, ripple: me, setState: Me, setKind: ne, setKeys: G, setLastKeys: ge } = c, U = Hf("enter"), C = () => {
    if (o.aborted) throw new zr();
  }, ue = (d, h) => new Promise((y, j) => {
    C();
    const N = () => {
      h(F), o.removeEventListener("abort", N), j(new zr());
    }, F = d(() => {
      o.removeEventListener("abort", N), o.aborted ? j(new zr()) : y();
    });
    o.addEventListener("abort", N, { once: !0 });
  }), J = () => ue((d) => requestAnimationFrame(d), cancelAnimationFrame), pe = (d) => ue((h) => setTimeout(h, d / oe), clearTimeout), Ce = (d) => {
    let h = !0;
    const y = () => {
      h && (h = !1, o.removeEventListener("abort", y), d());
    };
    return o.addEventListener("abort", y, { once: !0 }), y;
  }, ve = async (d, h) => {
    const y = performance.now(), j = d / oe;
    for (; ; ) {
      C();
      const N = Math.min(1, (performance.now() - y) / j);
      if (h(N), N === 1) return;
      await J();
    }
  }, de = (d) => {
    const h = [];
    for (let y = d; y && y !== u.current; y = y.parentElement) y.hasAttribute("data-target") && h.push(y);
    return h;
  }, Re = (d) => {
    const h = u.current;
    if (!h) return;
    const y = h.querySelectorAll("[data-cursor]");
    if (!y.length && !I.current) return;
    y.length && (I.current = !0);
    const j = h.getBoundingClientRect(), N = j.width / h.offsetWidth || 1, F = h.dataset.cursorBase ?? "pointer";
    let b = F;
    h.setAttribute("data-hit", "");
    const le = document.elementsFromPoint(j.left + d.x * N, j.top + d.y * N);
    h.removeAttribute("data-hit");
    const te = le.find((re) => {
      if (!h.contains(re) || re.closest(".ss-cursor, .ss-keys, .ss-ripple") || getComputedStyle(re).pointerEvents === "none" && !re.closest('[data-cursor], [data-target], button, a[href], [role="button"], [role="menuitem"], [role="option"], [role="tab"]')) return !1;
      let he = 1;
      for (let xe = re; xe && xe !== h.parentElement; xe = xe.parentElement) {
        const ze = getComputedStyle(xe);
        if (ze.visibility === "hidden") return !1;
        he *= Number(ze.opacity);
      }
      return he > 0.15;
    });
    if (te) {
      const re = te.closest('[data-cursor], button, a[href], [role="button"], [role="menuitem"], [role="option"], [role="tab"]');
      b = re && h.contains(re) && re.dataset.cursor ? re.dataset.cursor : F, b !== T.current && ne(b);
      return;
    }
    y.forEach((re) => {
      const he = re.getBoundingClientRect(), xe = (he.left - j.left) / N, ze = (he.top - j.top) / N;
      d.x >= xe && d.x <= xe + he.width / N && d.y >= ze && d.y <= ze + he.height / N && (b = re.dataset.cursor);
    }), b !== T.current && ne(b);
  };
  V.current = Re, A.current || Re(S.current);
  const Ee = (d) => {
    if (w.current === d) return;
    const h = de(d);
    de(w.current).forEach((y) => h.includes(y) || y.removeAttribute("data-hover")), h.forEach((y) => y.setAttribute("data-hover", "")), w.current = d;
  };
  let ae = H.current.id, z = 0;
  const Z = (d) => {
    var y;
    const h = Rc(d);
    return h === null ? null : ((y = u.current) == null ? void 0 : y.querySelector(`[data-target="${h}"]`)) ?? null;
  }, O = {
    get signal() {
      return o;
    },
    put(d) {
      o.aborted || Me((h) => ({ ...h, ...typeof d == "function" ? d(h) : d }));
    },
    async set(d) {
      var h;
      C(), O.put(d), await J(), await J(), (h = V.current) == null || h.call(V, S.current), C();
    },
    wait: async (d) => {
      C(), await pe(d);
    },
    rect: (d, h) => {
      const y = u.current, j = y == null ? void 0 : y.querySelector(`[data-target="${d}"]`);
      return !y || !j ? (Ar(`no element with data-target="${d}"`), Mc) : h != null && h.layout ? Bf(y, j) : Sl(y, j, ee.current);
    },
    center: (d) => Q(d),
    caret(d, h) {
      z++;
      const y = Z(d), j = u.current;
      if (!y || !j) return 0;
      const N = j.getBoundingClientRect(), F = N.width / j.offsetWidth || 1, b = N.left + h.x * F, le = N.top + h.y * F, te = [], re = document.createTreeWalker(y, NodeFilter.SHOW_TEXT), he = document.createRange();
      let xe = 0;
      const ze = (Oe) => {
        for (let rt = Oe.parentElement; rt; rt = rt === y ? null : rt.parentElement) {
          const De = getComputedStyle(rt);
          if (De.opacity === "0" || De.visibility === "hidden" || De.display === "none") return !0;
        }
        return !1;
      };
      for (let Oe = re.nextNode(); Oe; Oe = re.nextNode()) {
        const rt = Oe.textContent ?? "";
        if (!ze(Oe)) {
          for (let De = 0; De < rt.length; De++) {
            he.setStart(Oe, De), he.setEnd(Oe, De + 1);
            const ke = he.getBoundingClientRect();
            (ke.width || ke.height) && te.push({ left: ke.left, right: ke.right, mid: (ke.left + ke.right) / 2, top: ke.top, bottom: ke.bottom, at: xe + De });
          }
          xe += rt.length;
        }
      }
      if (!te.length || le < te[0].top) return 0;
      if (le > te[te.length - 1].bottom) return xe;
      let Ge = te[0];
      for (const Oe of te) Math.abs((Oe.top + Oe.bottom) / 2 - le) < Math.abs((Ge.top + Ge.bottom) / 2 - le) && (Ge = Oe);
      const Pe = te.filter((Oe) => Math.abs(Oe.top - Ge.top) < (Ge.bottom - Ge.top) / 2), sn = Pe.find((Oe) => Oe.mid > b);
      return sn ? sn.at : Pe[Pe.length - 1].at + 1;
    },
    async move(d, h) {
      C();
      const y = { ...S.current }, j = Q(d), N = Math.hypot(j.x - y.x, j.y - y.y);
      if (N < 0.5) return Ee(Z(d));
      const F = de(Z(d));
      Ee(de(w.current).find((xe) => F.includes(xe)) ?? null);
      const b = (h == null ? void 0 : h.duration) ?? Tr(260 + N * 0.9, 300, 650), le = Ai, te = Math.min(N * 0.08, 24), re = -(j.y - y.y) / N, he = (j.x - y.x) / N;
      await ve(b, (xe) => {
        const ze = le(xe), Ge = Math.sin(Math.PI * ze) * te, Pe = h != null && h.path ? h.path(ze, y, j) : { x: y.x + (j.x - y.x) * ze + re * Ge, y: y.y + (j.y - y.y) * ze + he * Ge };
        Y(Pe), Re(Pe), h != null && h.onMove && hc.flushSync(() => h.onMove(Pe, y, xe));
      }), C(), Ee(Z(d));
    },
    async click(d, h) {
      C(), d !== void 0 && (await O.move(d), await pe(120)), C();
      const y = d !== void 0 ? Z(d) : w.current, j = x.current, N = (R == null ? void 0 : R.style) === "touch", F = Ce(() => {
        j == null || j.removeAttribute("data-pressed"), y == null || y.removeAttribute("data-pressed"), N && vc(j);
      });
      try {
        N && (j == null || j.setAttribute("data-touching", ""), await pe(140), C());
        for (let b = 0; b < (h != null && h.double ? 2 : 1); b++)
          b && await pe(70), C(), j == null || j.setAttribute("data-pressed", "true"), R != null && R.ripple && me(S.current), y == null || y.setAttribute("data-pressed", h != null && h.right ? "right" : ""), await pe(h != null && h.double ? 80 : 100), C(), j == null || j.removeAttribute("data-pressed"), y == null || y.removeAttribute("data-pressed");
      } finally {
        F();
      }
    },
    async scroll(d, h, y) {
      var te, re;
      C();
      const j = Z(d);
      if (!j) return;
      const N = j.scrollTop;
      let F = typeof h == "number" ? h : N;
      if (typeof h == "string") {
        const he = Z(h);
        he && (F = N + (he.getBoundingClientRect().top - j.getBoundingClientRect().top) / Ff(u.current, ee.current) - ((y == null ? void 0 : y.offset) ?? 0));
      }
      if (F = Tr(F, 0, j.scrollHeight - j.clientHeight), R) {
        const he = Sl(u.current, j, ee.current || 1), xe = S.current;
        xe.x >= he.x + 8 && xe.x <= he.x + he.width - 8 && xe.y >= he.y + 8 && xe.y <= he.y + he.height - 8 || (await this.move({ x: he.x + he.width * 0.6, y: he.y + he.height * 0.55 }), await this.wait(120));
      }
      const b = (te = j.parentElement) != null && te.classList.contains("ss-scroller") ? j.parentElement : null;
      b == null || b.setAttribute("data-scrolling", "");
      const le = Ce(() => b == null ? void 0 : b.removeAttribute("data-scrolling"));
      try {
        await ve((y == null ? void 0 : y.duration) ?? Tr(420 + Math.abs(F - N) * 1.2, 500, 1400), (he) => {
          j.scrollTop = N + (F - N) * Ai(he), j.toggleAttribute("data-scrolled", j.scrollTop > 0.5), Pc(j);
        }), C();
      } finally {
        le();
      }
      Ne(), (re = V.current) == null || re.call(V, S.current);
    },
    async snap(d, h) {
      var N;
      C();
      const y = h ? (N = u.current) == null ? void 0 : N.querySelector(`[data-target="${h}"]`) : u.current;
      y == null || y.setAttribute("data-instant", "");
      const j = Ce(() => y == null ? void 0 : y.removeAttribute("data-instant"));
      try {
        O.put(d), await J(), await J(), C();
      } finally {
        j();
      }
    },
    async key(d) {
      C();
      const h = Df(d), y = ++ae, j = H.current;
      ge(j.caps.length ? { ...j, show: !1, down: !1 } : null), G({ id: y, caps: h, show: !1, down: !1 }), await J(), await J(), C(), G({ id: y, caps: h, show: !0, down: !1 }), await pe(180), C(), G({ id: y, caps: h, show: !0, down: !0 }), await pe(140), C(), G({ id: y, caps: h, show: !0, down: !1 }), pe(600).then(() => {
        ae === y && !o.aborted && G({ id: y, caps: h, show: !1, down: !1 });
      }, (N) => {
        N instanceof zr || console.error("[stageshow] script error", N);
      });
    },
    async stagger(d, h, y = 60) {
      await Promise.all(
        d.map(async (j, N) => {
          N && await pe(y * N), C(), await h(j, N);
        })
      );
    },
    mark(d) {
      var h;
      o.aborted || (h = u.current) == null || h.setAttribute("data-mark", d);
    },
    async cursor(d) {
      C(), ne(d), await J();
    },
    async type(d, h, y) {
      const j = (y == null ? void 0 : y.interval) ?? 35;
      for (let N = 0; N <= h.length; N++)
        C(), Me((F) => ({ ...F, [d]: h.slice(0, N) })), await pe(j * (0.7 + 0.6 * Vf(N)));
    },
    place(d) {
      var y;
      if (o.aborted) return;
      const h = Q(d);
      Y(h), (y = V.current) == null || y.call(V, h);
    },
    async enter(d, h) {
      C();
      const y = Q(d), j = u.current, N = { x: 0, y: 0, w: j.offsetWidth, h: j.offsetHeight }, F = 40, b = [y.x - N.x, N.x + N.w - y.x, y.y - N.y, N.y + N.h - y.y], le = b.indexOf(Math.min(...b)), te = le === 0 ? { x: N.x - F, y: y.y + N.h * 0.12 } : le === 1 ? { x: N.x + N.w + F * 0.4, y: y.y + N.h * 0.12 } : le === 2 ? { x: y.x - N.w * 0.06, y: N.y - F } : { x: y.x + N.w * 0.06, y: N.y + N.h + F * 0.4 };
      Y(te), Ee(null), await ve((h == null ? void 0 : h.duration) ?? 700, (re) => {
        const he = U(re), xe = { x: te.x + (y.x - te.x) * he, y: te.y + (y.y - te.y) * he };
        Y(xe), Re(xe);
      }), C(), Ee(Z(d));
    },
    async drag(d, h, y) {
      var Oe, rt, De;
      C();
      const j = { ...S.current }, N = Q(d), F = Math.hypot(N.x - j.x, N.y - j.y);
      Ee(null);
      const b = T.current, le = b === "ibeam" || b === "crosshair", te = !le && (y == null ? void 0 : y.cursor) !== "preserve", re = (R == null ? void 0 : R.style) === "touch", he = (ke) => {
        const Et = 1.1428571428571428;
        return ke < 0.25 ? ke * ke / (2 * 0.25) * Et : (ke - 0.25 / 2) * Et;
      };
      re && ((Oe = x.current) == null || Oe.setAttribute("data-touching", ""), await pe(140), C());
      const xe = re ? ((rt = x.current) == null ? void 0 : rt.querySelector(".ss-cursor__streak")) ?? null : null, ze = [], Ge = (ke) => {
        ze.unshift({ ...ke }), ze.length > 9 && ze.pop();
        const mt = ze[ze.length - 1], Et = ke.x - mt.x, $t = ke.y - mt.y, Ut = Math.min(Math.hypot(Et, $t), 100);
        xe && (xe.style.width = `${Ut}px`, xe.style.left = `${-Ut}px`, xe.style.transform = `rotate(${Math.atan2($t, Et)}rad)`);
      };
      A.current = !0;
      const Pe = x.current, sn = Ce(() => {
        A.current = !1, Pe == null || Pe.removeAttribute("data-pressed"), Pe == null || Pe.removeAttribute("data-swiping"), re && vc(Pe);
      });
      try {
        Pe == null || Pe.setAttribute("data-pressed", "true"), await pe(re ? 170 : 60), re && (xe && (xe.style.width = "0px"), Pe == null || Pe.setAttribute("data-swiping", "")), C(), te && !re && ne("grab"), re || await pe(70), C(), Pe == null || Pe.removeAttribute("data-pressed");
        const ke = le ? 0 : Math.min(F * 0.06, 18), mt = F ? -(N.y - j.y) / F : 0, Et = F ? (N.x - j.x) / F : 0, $t = le && Math.abs(N.y - j.y) > 6;
        $t && N.y > j.y && N.x < j.x - 2 && Ar("a text selection that ends left of where it starts overshoots and shrinks back; select text that starts a line, or fits on one");
        const Ut = z;
        await ve(re ? (y == null ? void 0 : y.duration) ?? Tr(180 + F * 0.5, 240, 300) : (y == null ? void 0 : y.duration) ?? Tr(360 + F * 1.1, 450, 900), (on) => {
          var qt;
          const vt = re ? he(on) : Ai(on), an = Math.sin(Math.PI * vt) * ke, Zt = $t ? 1 - (1 - vt) * (1 - vt) : vt, kn = $t ? vt * vt : vt, lt = ((qt = y == null ? void 0 : y.path) == null ? void 0 : qt.call(y, vt, j, N)) ?? { x: j.x + (N.x - j.x) * kn + mt * an, y: j.y + (N.y - j.y) * Zt + Et * an };
          hc.flushSync(() => h == null ? void 0 : h(lt, j, on)), Y(lt), re && Ge(lt);
        }), le && h && z === Ut && Ar("selection drift: a text selection drag never read a.caret(), so the highlight is not under the I-beam; set it from a.caret(name, at) in onMove"), C(), te && !re && ne(b === "grab" ? "pointer" : b);
      } finally {
        sn();
      }
      (De = V.current) == null || De.call(V, N);
    },
    layout: B
  };
  for (const d of Object.keys(O)) {
    const h = O[d];
    typeof h == "function" && (O[d] = (...y) => {
      const j = h.apply(O, y);
      return j instanceof Promise && j.catch((N) => {
        N instanceof zr || console.error("[stageshow] script error", N);
      }), j;
    });
  }
  return O;
}
function Kf(o, c, u, x) {
  const S = Object.keys(c).filter(
    (w) => JSON.stringify(o[w]) !== JSON.stringify(c[w])
  );
  S.length && Ar(`loop seam: state still differs from initial at the end of the script (${S.join(", ")})`), x && Math.hypot(u.x - x.x, u.y - x.y) > 1 && Ar("loop seam: cursor does not end where it starts");
}
function Yf() {
  return /* @__PURE__ */ s.jsx("svg", { height: "24", width: "24", viewBox: "0 0 32 32", fill: "none", children: /* @__PURE__ */ s.jsxs("g", { transform: "translate(10 7)", children: [
    /* @__PURE__ */ s.jsx("path", { d: "m6.148 18.473 1.863-1.003 1.615-.839-2.568-4.816h4.332l-11.379-11.408v16.015l3.316-3.221z", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("path", { d: "m6.431 17 1.765-.941-2.775-5.202h3.604l-8.025-8.043v11.188l2.53-2.442z", fill: "#000" })
  ] }) });
}
function Xf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "10", height: "16", viewBox: "0 0 10 16", fill: "none", overflow: "visible", children: [
    /* @__PURE__ */ s.jsx("path", { d: "M3 1H7M3 15H7M5 1V15", style: { stroke: "var(--ss-cursor-edge, #fff)" }, strokeWidth: "2.6", strokeLinecap: "round" }),
    /* @__PURE__ */ s.jsx("path", { d: "M3 1H7M3 15H7M5 1V15", style: { stroke: "var(--ss-cursor-line, #000)" }, strokeWidth: "1", strokeLinecap: "round" })
  ] });
}
function Gf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "17", height: "17", viewBox: "0 0 17 17", fill: "none", overflow: "visible", children: [
    /* @__PURE__ */ s.jsx("path", { d: "M8.5 0V17M0 8.5H17", style: { stroke: "var(--ss-cursor-edge, #fff)" }, strokeWidth: "2.6" }),
    /* @__PURE__ */ s.jsx("path", { d: "M8.5 0V17M0 8.5H17", style: { stroke: "var(--ss-cursor-line, #000)" }, strokeWidth: "1" })
  ] });
}
function Zf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "26", height: "26", viewBox: "0 0 32 32", fill: "none", children: [
    /* @__PURE__ */ s.jsx(
      "path",
      {
        d: "M10.6 6a1.7 1.7 0 0 1 3.4 0v6.6a1.3 1.3 0 0 1 2.6 0v.7a1.3 1.3 0 0 1 2.6 0v.7a1.3 1.3 0 0 1 2.6 0V19c0 3.1-2 5.6-5 5.6h-2.6c-2 0-3.3-.9-4.4-2.4l-3.1-4.1c-.6-.9-.4-2 .5-2.5.8-.4 1.7-.2 2.3.5l1.1 1.4V6Z",
        fill: "#fff",
        stroke: "#000",
        strokeWidth: "1.1",
        strokeLinejoin: "round"
      }
    ),
    /* @__PURE__ */ s.jsx("path", { d: "M14 12.6v3.6M16.6 13.3v3M19.2 14v2.6", stroke: "#000", strokeWidth: "1", strokeLinecap: "round" })
  ] });
}
function qf() {
  return /* @__PURE__ */ s.jsx("svg", { width: "26", height: "26", viewBox: "0 0 32 32", fill: "none", children: /* @__PURE__ */ s.jsxs("g", { transform: "translate(7 6)", children: [
    /* @__PURE__ */ s.jsx("path", { d: "m4.5557 8.5742c-.098-.375-.196-.847-.406-1.552-.167-.557-.342-.859-.47-1.233-.155-.455-.303-.721-.496-1.181-.139-.329-.364-1.048-.457-1.44-.119-.509.033-.924.244-1.206.253-.339.962-.49 1.357-.351.371.13.744.512.916.788.288.46.357.632.717 1.542.393.992.564 1.918.611 2.231l.085.452c-.001-.04-.043-1.122-.044-1.162-.035-1.029-.06-1.823-.038-2.939.002-.126.064-.587.084-.715.078-.5.305-.8.673-.979.412-.201.926-.215 1.401-.017.423.173.626.55.687 1.022.014.109.094.987.093 1.107-.013 1.025.006 1.641.015 2.174.004.231.003 1.625.017 1.469.061-.656.094-3.189.344-3.942.144-.433.405-.746.794-.929.431-.203 1.113-.07 1.404.243.285.305.446.692.482 1.153.032.405-.019.897-.02 1.245 0 .867-.021 1.324-.037 2.121-.001.038-.015.298.023.182.094-.28.188-.542.266-.745.049-.125.241-.614.359-.859.114-.234.211-.369.415-.688.2-.313.415-.448.668-.561.54-.235 1.109.112 1.301.591.086.215.009.713-.028 1.105-.061.647-.254 1.306-.352 1.648-.128.447-.274 1.235-.34 1.601-.072.394-.234 1.382-.359 1.82-.086.301-.371.978-.652 1.384 0 0-1.074 1.25-1.192 1.812-.117.563-.078.567-.101.965-.024.399.121.923.121.923s-.802.104-1.234.034c-.391-.062-.875-.841-1-1.078-.172-.328-.539-.265-.682-.023-.225.383-.709 1.07-1.051 1.113-.668.084-2.054.03-3.139.02 0 0 .185-1.011-.227-1.358-.305-.26-.83-.784-1.144-1.06l-.832-.921c-.284-.36-.629-1.093-1.243-1.985-.348-.504-1.027-1.085-1.284-1.579-.223-.425-.331-.954-.19-1.325.225-.594.675-.897 1.362-.832.519.05.848.206 1.238.537.225.19.573.534.75.748.163.195.203.276.377.509.23.307.302.459.214.121", fill: "#fff" }),
    /* @__PURE__ */ s.jsxs("g", { stroke: "#000", strokeLinecap: "round", strokeWidth: ".75", children: [
      /* @__PURE__ */ s.jsx("path", { d: "m4.5557 8.5742c-.098-.375-.196-.847-.406-1.552-.167-.557-.342-.859-.47-1.233-.155-.455-.303-.721-.496-1.181-.139-.329-.364-1.048-.457-1.44-.119-.509.033-.924.244-1.206.253-.339.962-.49 1.357-.351.371.13.744.512.916.788.288.46.357.632.717 1.542.393.992.564 1.918.611 2.231l.085.452c-.001-.04-.043-1.122-.044-1.162-.035-1.029-.06-1.823-.038-2.939.002-.126.064-.587.084-.715.078-.5.305-.8.673-.979.412-.201.926-.215 1.401-.017.423.173.626.55.687 1.022.014.109.094.987.093 1.107-.013 1.025.006 1.641.015 2.174.004.231.003 1.625.017 1.469.061-.656.094-3.189.344-3.942.144-.433.405-.746.794-.929.431-.203 1.113-.07 1.404.243.285.305.446.692.482 1.153.032.405-.019.897-.02 1.245 0 .867-.021 1.324-.037 2.121-.001.038-.015.298.023.182.094-.28.188-.542.266-.745.049-.125.241-.614.359-.859.114-.234.211-.369.415-.688.2-.313.415-.448.668-.561.54-.235 1.109.112 1.301.591.086.215.009.713-.028 1.105-.061.647-.254 1.306-.352 1.648-.128.447-.274 1.235-.34 1.601-.072.394-.234 1.382-.359 1.82-.086.301-.371.978-.652 1.384 0 0-1.074 1.25-1.192 1.812-.117.563-.078.567-.101.965-.024.399.121.923.121.923s-.802.104-1.234.034c-.391-.062-.875-.841-1-1.078-.172-.328-.539-.265-.682-.023-.225.383-.709 1.07-1.051 1.113-.668.084-2.054.03-3.139.02 0 0 .185-1.011-.227-1.358-.305-.26-.83-.784-1.144-1.06l-.832-.921c-.284-.36-.629-1.093-1.243-1.985-.348-.504-1.027-1.085-1.284-1.579-.223-.425-.331-.954-.19-1.325.225-.594.675-.897 1.362-.832.519.05.848.206 1.238.537.225.19.573.534.75.748.163.195.203.276.377.509.23.307.302.459.214.121", strokeLinejoin: "round" }),
      /* @__PURE__ */ s.jsx("path", { d: "m11.566 12.734v-3.459" }),
      /* @__PURE__ */ s.jsx("path", { d: "m9.551 12.746-.016-3.473" }),
      /* @__PURE__ */ s.jsx("path", { d: "m7.555 9.305.021 3.426" })
    ] })
  ] }) });
}
function Jf() {
  return /* @__PURE__ */ s.jsx("svg", { width: "30", height: "30", viewBox: "0 0 32 32", fill: "none", children: /* @__PURE__ */ s.jsxs("g", { transform: "translate(8 9)", children: [
    /* @__PURE__ */ s.jsx("path", { d: "m3.44281398 1.68449726c-.74326136.27630142-1.05584685.8131257-1.07636853 1.38003696-.01344897.37336893.06665513.72649286.23114214 1.18694303-.02596219-.07267623.09676488.29282004.12116236.37362273.05052942.16918921-.4865367-.05865774-.81377307.00741883-.36363321.07113868-.84783757.38332307-1.10006887.79754775-.29643467.48542737-.3109609 1.04368567-.08235979 2.04824266.12491868.54736183.36572145 1.00836814.71076689 1.44594879.15329951.1944118.5713628.64726015.60307236.6875974l.84854343.94062339c.15080214.1358526.25794954.2361946.57590427.5380259.3147558.2987762.4647038.4380078.60308951.555976.05846214.0492474.10784267.1797116.12740685.3736249.01609788.1595565.01049553.3375341-.0090192.5090254-.00674888.0593077-.01325791.1020883-.01698742.1224696-.04189161.228932.13269563.4403386.36541902.4424835.21585671.0019894.38528595.0046546.82216479.0123538.09483476.0016698.09483476.0016698.18993053.0033129 1.16876447.0200186 1.75308289.0147904 2.17807912-.0385723.45429894-.0572869.92650915-.6110188 1.32698393-1.2957591.34289141.6108338.81859723 1.2057867 1.2995685 1.2820532.1510118.0244148.3353555.0322555.548787.0275887.1606725-.0035131.3307029-.0140241.5021961-.0293376.1276907-.0114022.2293359-.0228648.29003-.0307451.2258836-.0293282.373669-.251611.3133108-.4712481-.0130351-.0474332-.0339838-.1345011-.0551094-.2441635-.0245945-.1276687-.0423383-.2523857-.0503381-.365988-.0050217-.0713101-.0059948-.1359317-.0027687-.1918983.0059157-.0980798.0077938-.1530073.0108033-.281125.0010795-.0448938.0010795-.0448938.0024606-.0845172.0054208-.1364475.0233824-.2649146.0815132-.544638.0250088-.1201275.1473169-.352189.3398902-.639435.0571394-.0852302.1195783-.1742239.1864664-.26609712.1272143-.17473362.2641361-.35131772.4011075-.52030772.082051-.10123129.145482-.17695689.1808122-.21807676.2967593-.42378347.612817-1.11823437.7291396-1.52536348.1117407-.39153936.202351-1.12501196.254373-1.81690429.029923-.39968605.0410555-.72381216.0410555-1.23011613.0000742-.09758414.0000742-.09758414.0002975-.17670236.0003569-.11115478.0003569-.11115478.000115-.20711835-.0008934-.15683883-.0055282-.31323355-.0207085-.69507578-.0313109-.81293139-.4771727-1.33911388-1.1344906-1.44058831-.559108-.08631314-1.0586051.08188477-1.2779293.31625977-.0755526.08073733.0036753-.2781823-.2159489-.62316278-.1644465-.25841586-.593184-.58905957-.9209287-.65355552-.335487-.06535532-.73539548-.05811715-1.1017193.00667481-.32093157.05742909-.68608434.33741751-.87176225.64688068-.12411885.20686477.03884667-.00592296-.09368743-.23401341-.18231052-.31422641-.60754287-.59486422-1.01411454-.67799709-.34643562-.07139428-.74182572-.04452925-1.09945614.0633873-.43336319.1291117-1.01795827.61460976-.94899189 1.15552627-.34375-.54091651-1.25026717-.691379-1.97906097-.42111797z", fill: "#000" }),
    /* @__PURE__ */ s.jsx("path", { d: "m7.31951013 1.62138197c.20710357.04234751.44724204.20083012.51632974.31990811.08404358.1446387.15562749.36413806.21048667.6366124.02933373.14569467.12179446 1.2125285.29383112 1.32370243.41279229.04533731.41279229.04533731.52658055-.12364345.03545705-.07383858.03545705-.07383858.04226523-.1029106.01416796-.06009544.02463332-.12677987.0351322-.21754028l.00854738-.07915386.00047673-.00942804.00327525-.03167185c.01085148-.11424313.04184125-.4312127.05388392-.53034902.03788792-.31189663.08766449-.52757784.13944093-.6138719.0713024-.11883734.31942298-.28274442.43149612-.30279961.2804398-.04960082.58940103-.05519288.82623993-.00905543.1084394.02134018.3709471.22378689.432331.32024744.1291079.20279957.2524316.84889766.3225486 1.4970065-.0102194.04624251-.0102194.04624251.1640069.28984194.5843296-.06677889.5843296-.06677889.5703629-.17490247.0159511-.03856429.0284824-.08294031.045969-.15118961.0423876-.16089067.0697594-.25204451.111066-.35549917.0288558-.07227096.0592914-.13391873.0904889-.18278042.1209187-.19031132.4335712-.319392.7077174-.27707028.2943447.04543991.4816904.26653537.4994912.72869815.0148821.37434892.0193146.5239164.0201469.6700184l-.0004247.37954865c0 .48831141-.0104951.79388164-.0389535 1.17400348-.0480918.63962116-.1348512 1.34192123-.227649 1.66708484-.0946325.33121345-.3766371.95084197-.6003915 1.27298482-.0161892.01580846-.0841508.09694273-.1710333.20413492-.1445842.17838247-.2892181.36491271-.4247891.5511244-.0723398.09936149-.1402862.19620479-.2030964.2898938-.2440054.36396314-.400553.66098894-.4512157.90434304-.0659304.3172546-.0893838.4850003-.0966379.6675968-.0017072.0490782-.0017072.0490782-.002845.096677-.0028064.119476-.004437.1671639-.0097087.2545848-.0052654.091322-.0038193.187354.00332.2887353.0103318.1467182.1058713.3478531.1058713.3478531s-.2321503-.0119819-.3742084-.0088758c-.1718098.0037567-.3147843-.0023244-.4138162-.0183342-.1440353-.0228411-.53014068-.5057331-.7278511-.8821737-.30227042-.5764228-1.03604858-.5484427-1.33684295-.0394061-.26854779.4591613-.65918083.9172326-.7740684.9317199-.37404082.0469647-.94643778.0520862-2.07160079.0328144-.09480875-.0016381-.46003446-.0128683-.64600494-.0157445-.18597048-.0028763.05008807-.1790283.02786486-.399297-.03726222-.36933-.15125405-.6704984-.38877094-.8705429-.12241569-.1043631-.26774964-.2393104-.56509654-.5215613-.33323493-.3163366-.44236499-.4185353-.57290215-.533275l-.80130455-.89071892c-.03955779-.05174211-.45812831-.5051399-.5872217-.6688539-.28069963-.35597842-.47062947-.71959073-.56844755-1.14820437-.18921973-.83150113-.1793328-1.21146622-.00855589-1.49112273.13743587-.2257023.43815377-.4195862.60596039-.45241793.17165981-.03465512.55153059-.01648617.62179422.02229321.09902279.05401056.13357243.07300285.16379074.09097645.03572494.02124891.05965747.03799198.08182912.05708809.03426437.02951139.07235014.07170412.12420211.14044502.03611591.04821025.07806642.1053997.1423779.19304882.06054643.0816627.09183576.12069421.13369221.1590035.28038907.25662728.68391532.03238058.65052057-.32606956-.00567036-.06086415-.02203766-.12694598-.05458621-.23708502-.04356824-.15021272.00433013-.05284275-.26002629-.56642281-.08720664-.16942124-.13955864-.28835362-.17428227-.4046158l-.03412852-.10219113c-.03838756-.11059767-.09558223-.26854489-.12612861-.35199347l-.02009957-.05467087.002.008-.05974804-.17751191c-.09232236-.28807194-.13413567-.51358087-.12645475-.72681781.01040781-.28751553.16037753-.54506871.58790983-.70400047.40142488-.1488616 1.07786076.00117106 1.20581167.27856864.04319814.09369738.08927466.21199471.13900415.35457792l.03930997.11680217c.05539717.16759437.13470873.41493582.13860471.42816881.02724222.08344874.0471839.13860719.06943813.18441246.00217869.06301886.00217869.06301886.35429398.23177937.41699479-.29154152.41699479-.29154152.38019201-.37525838.00571063-.08773482.00758408-.17356287.00965287-.37317647.00242546-.23402898.00423842-.33154773.00994479-.45966208.01316411-.29554918.0437926-.51142116.09291227-.63864415.09160418-.23801371.25279279-.40993649.4432431-.46667832.24458613-.07380253.51465245-.09215236.73323569-.04710649zm1.21356228 4.27672201c-.20710459.00095412-.37422255.16961903-.37326843.37672361l.016 3.473c.00095412.20710459.16961903.37422251.37672361.37326841.20710459-.0009541.37422255-.16961901.37326843-.37672359l-.016-3.473c-.00095412-.20710459-.16961903-.37422255-.37672361-.37326843zm2.03332759.00229602c-.2071068 0-.375.16789322-.375.375v3.459c0 .20710678.1678932.375.375.375s.375-.16789322.375-.375v-3.459c0-.20710678-.1678932-.375-.375-.375zm-4.01399856.02930704c-.20710289.00126946-.37396385.17018863-.3726944.37729152l.021 3.426c.00126946.20710289.17018863.37396384.37729152.37269444.20710289-.0012695.37396385-.17018867.3726944-.37729156l-.021-3.426c-.00126946-.20710289-.17018863-.37396385-.37729152-.3726944z", fill: "#fff" })
  ] }) });
}
function bf() {
  return /* @__PURE__ */ s.jsxs("svg", { width: "16", height: "16", viewBox: "0 0 20 20", fill: "none", xmlns: "http://www.w3.org/2000/svg", children: [
    /* @__PURE__ */ s.jsx("circle", { cx: "10", cy: "10", r: "8", stroke: "rgba(0,0,0,0.15)", strokeWidth: "2" }),
    /* @__PURE__ */ s.jsx("path", { d: "M10 2A8 8 0 0 1 18 10", stroke: "black", strokeWidth: "2", strokeLinecap: "round" })
  ] });
}
const yc = "M0-8.4 2.55-3.65H-2.55ZM0 8.4 2.55 3.65H-2.55Z";
function Di({ turn: o }) {
  return /* @__PURE__ */ s.jsx("svg", { width: "21", height: "21", viewBox: "-14 -14 28 28", overflow: "visible", children: /* @__PURE__ */ s.jsxs("g", { transform: `rotate(${o})`, strokeLinejoin: "round", children: [
    /* @__PURE__ */ s.jsx("path", { d: yc, style: { fill: "var(--ss-cursor-edge, #fff)", stroke: "var(--ss-cursor-edge, #fff)" }, strokeWidth: "3.2" }),
    /* @__PURE__ */ s.jsx("path", { d: yc, style: { fill: "var(--ss-cursor-line, #000)", stroke: "var(--ss-cursor-line, #000)" }, strokeWidth: "1.2" })
  ] }) });
}
const e0 = () => /* @__PURE__ */ s.jsx(Di, { turn: 0 }), t0 = () => /* @__PURE__ */ s.jsx(Di, { turn: 90 }), n0 = () => /* @__PURE__ */ s.jsx(Di, { turn: -45 }), r0 = () => /* @__PURE__ */ s.jsx(Di, { turn: 45 }), gc = {
  pointer: Yf,
  ibeam: Xf,
  crosshair: Gf,
  hand: Zf,
  open: qf,
  grab: Jf,
  wait: bf,
  "resize-ns": e0,
  "resize-ew": t0,
  "resize-nwse": n0,
  "resize-nesw": r0
}, l0 = {
  pointer: { x: 7.5, y: 5.25 },
  ibeam: { x: 5, y: 8 },
  crosshair: { x: 8.5, y: 8.5 },
  hand: { x: 9.75, y: 3.25 },
  open: { x: 11.7, y: 10.4 },
  grab: { x: 12, y: 12 },
  wait: { x: 8, y: 8 },
  "resize-ns": { x: 10.5, y: 10.5 },
  "resize-ew": { x: 10.5, y: 10.5 },
  "resize-nwse": { x: 10.5, y: 10.5 },
  "resize-nesw": { x: 10.5, y: 10.5 }
}, i0 = { x: 4, y: 3 };
function s0() {
  return /* @__PURE__ */ s.jsx("svg", { width: "22", height: "22", viewBox: "0 0 22 22", className: "ss-cursor__arrow", "aria-hidden": !0, children: /* @__PURE__ */ s.jsx("path", { d: "M4 3 18.5 9.6 11.8 11.8 9.6 18.5Z" }) });
}
function o0({ cursorRef: o, style: c = "real", kind: u }) {
  return /* @__PURE__ */ s.jsxs("div", { ref: o, className: "ss-cursor", "data-style": c, "data-kind": u, "aria-hidden": !0, children: [
    c === "touch" && /* @__PURE__ */ s.jsx("span", { className: "ss-cursor__streak" }),
    /* @__PURE__ */ s.jsxs("div", { className: "ss-cursor__press", children: [
      (c === "circle" || c === "touch") && /* @__PURE__ */ s.jsx("span", { className: "ss-cursor__dot" }),
      c !== "circle" && c !== "touch" && Object.keys(gc).map((x) => {
        const S = c === "arrow";
        if (S && x !== "pointer" && x !== "ibeam") return null;
        const w = S && x === "pointer" ? s0 : gc[x], T = S && x === "pointer" ? i0 : l0[x], H = S && u !== "ibeam" ? "pointer" : u;
        return /* @__PURE__ */ s.jsx(
          "div",
          {
            className: "ss-cursor__glyph",
            "data-glyph": x,
            "data-active": x === H,
            style: { marginLeft: -T.x, marginTop: -T.y, transformOrigin: `${T.x}px ${T.y}px` },
            children: /* @__PURE__ */ s.jsx(w, {})
          },
          x
        );
      })
    ] })
  ] });
}
function a0(o, c) {
  const u = document.createElement("span");
  u.className = "ss-ripple", u.style.left = `${c.x}px`, u.style.top = `${c.y}px`, o.appendChild(u), u.addEventListener("animationend", () => u.remove());
}
const Tc = P.createContext({
  theme: "light",
  palette: "accent",
  fidelity: "standard",
  layout: "wide"
}), u0 = () => P.useContext(Tc), zc = P.createContext(!1);
function Ii() {
  const o = P.useContext(zc), [c, u] = P.useState(!1);
  return P.useEffect(() => {
    const x = window.matchMedia("(prefers-reduced-motion: reduce)"), S = () => u(x.matches);
    return S(), x.addEventListener("change", S), () => x.removeEventListener("change", S);
  }, []), o || c;
}
const lr = {
  now: () => performance.now(),
  raf: (o) => requestAnimationFrame(o),
  cancelRaf: (o) => cancelAnimationFrame(o),
  // Layout must finish even when a preview is paused. Keep these callbacks
  // separate: running arbitrary motion RAFs at a frozen timestamp can still
  // advance a spring that integrates once per callback.
  layoutRaf: (o) => {
    var c;
    return ((c = lr.recording) == null ? void 0 : c.requestLayoutFrame(o)) ?? requestAnimationFrame(o);
  },
  cancelLayoutRaf: (o) => {
    const c = lr.recording;
    c ? c.cancelLayoutFrame(o) : cancelAnimationFrame(o);
  },
  timeout: (o, c) => window.setTimeout(o, c),
  clearTimeout: (o) => window.clearTimeout(o),
  /** The recorder's control while one drives the page, else null. */
  get recording() {
    var o;
    return typeof window > "u" ? null : ((o = window.__stageshow) == null ? void 0 : o.clock) ?? null;
  }
}, c0 = {};
function Ft({
  width: o,
  height: c,
  initial: u = c0,
  script: x,
  poster: S,
  cursor: w,
  hover: T,
  play: H = "loop",
  compact: A,
  keys: I = "bottom",
  palette: V = "accent",
  greys: ee,
  fidelity: oe = "standard",
  specimen: B,
  unframed: R,
  speed: Q = 1,
  accent: Y,
  tokens: Ne,
  ground: me,
  fill: Me = !1,
  theme: ne = "light",
  className: G,
  children: ge
}) {
  const U = H === "hover" && typeof window < "u" && window.matchMedia("(hover: none)").matches ? "once" : H, [C, ue] = P.useState("wide"), J = P.useRef(C);
  J.current = C;
  const pe = () => {
    const D = w.at;
    return typeof D == "object" && "wide" in D ? D[J.current] : D;
  }, [Ce, ve] = P.useState(!1), de = C === "compact" && A ? A.width : o, Re = C === "compact" && A ? A.height : c, Ee = P.useRef(null), ae = P.useRef(null), z = P.useRef(null), Z = Ii(), O = !x || Z, [d, h] = P.useState(() => O && S ? S : u), y = P.useRef(d);
  y.current = d;
  const [j, N] = P.useState(1), F = P.useRef(1);
  F.current = j;
  const b = typeof window > "u" ? {} : window.__stageshow ?? {}, le = Q / (b.slow ?? 1), te = b.theme ?? ne, [re, he] = P.useState((w == null ? void 0 : w.kind) ?? "pointer"), xe = (D) => {
    const ye = ae.current;
    !ye || Z || a0(ye, D);
  }, ze = P.useRef(re);
  ze.current = re;
  const [Ge, Pe] = P.useState({ id: 0, caps: [], show: !1, down: !1 }), [sn, Oe] = P.useState(null), rt = P.useRef(Ge);
  rt.current = Ge;
  const De = P.useRef({ x: 0, y: 0 }), ke = P.useRef(null), [mt, Et] = P.useState(0), $t = P.useRef(!1), Ut = P.useRef(!1), on = P.useRef(null);
  P.useLayoutEffect(() => {
    const D = Ee.current;
    if (!D) return;
    const ye = () => {
      var bt, Sn;
      const Ae = D.clientWidth, it = !!((bt = D.parentElement) != null && bt.closest("[data-ss-wide]")), _t = A && !it && Ae < A.below ? "compact" : "wide";
      ue(_t);
      const ft = Me || !!((Sn = D.parentElement) != null && Sn.closest("[data-ss-fill]"));
      ve(ft);
      const Se = _t === "compact" ? A.width : o, Je = Math.min(ft ? 2 : 1, Ae / Se);
      N(Je), Et(Math.max(0, (Ae - Se * Je) / 2));
    };
    ye();
    const fe = new ResizeObserver(ye);
    fe.observe(D);
    const Ue = new MutationObserver(ye);
    for (let Ae = D.parentElement; Ae; Ae = Ae.parentElement)
      Ue.observe(Ae, { attributes: !0, attributeFilter: ["data-ss-wide", "data-ss-fill"] });
    return () => {
      fe.disconnect(), Ue.disconnect();
    };
  }, [o, A == null ? void 0 : A.below, A == null ? void 0 : A.width, Me]);
  const [vt, an] = P.useState({}), Zt = P.useCallback(() => {
    const D = ae.current;
    if (!D) return {};
    const ye = {}, fe = D.querySelectorAll("[data-target]");
    if (!fe.length) return ye;
    const Ue = zo(D, F.current);
    return fe.forEach((Ae) => {
      ye[Ae.dataset.target] = $f(D, Ae, F.current, Ue);
    }), ye;
  }, []), kn = P.useRef({ n: 0, frame: 0, owed: !1 }), lt = P.useCallback(() => {
    const D = kn.current;
    if (D.frame || (D.frame = lr.layoutRaf(() => {
      if (D.n = 0, D.frame = 0, !D.owed) return;
      D.owed = !1;
      const fe = Zt();
      an((Ue) => mc(Ue, fe) ? Ue : fe);
    })), D.n >= 4) {
      D.owed = !0;
      return;
    }
    D.n++;
    const ye = Zt();
    an((fe) => mc(fe, ye) ? fe : ye);
  }, [Zt]);
  P.useLayoutEffect(lt), P.useLayoutEffect(() => () => {
    lr.cancelLayoutRaf(kn.current.frame), kn.current = { n: 0, frame: 0, owed: !1 };
  }, []), P.useEffect(() => {
    const D = ae.current;
    if (D)
      return D.addEventListener("transitionend", lt), D.addEventListener("animationend", lt), () => {
        D.removeEventListener("transitionend", lt), D.removeEventListener("animationend", lt);
      };
  }, [lt]);
  const qt = P.useCallback((D) => vt[D] ?? Mc, [vt]), [Fi, Ir] = P.useState(!0);
  P.useLayoutEffect(() => {
    Ir(!0);
    let D = !0, ye = 0;
    const fe = () => {
      ye = lr.layoutRaf(() => {
        ye = lr.layoutRaf(() => D && Ir(!1));
      });
    };
    return !document.fonts || document.fonts.status === "loaded" ? fe() : document.fonts.ready.then(() => D && fe()), () => {
      D = !1, lr.cancelLayoutRaf(ye);
    };
  }, [C]);
  const un = P.useRef(0), Vn = P.useRef(0), cn = P.useRef(!1), dn = P.useRef(null), Jt = P.useCallback((D) => {
    Vn.current && !cn.current && Math.hypot(D.x - De.current.x, D.y - De.current.y) > 0.5 && (cn.current = !0, dn.current ?? (dn.current = performance.now() - Vn.current)), De.current = D, un.current = performance.now();
    const ye = z.current;
    ye && (ye.style.transform = `translate(${D.x}px, ${D.y}px)`, ye.removeAttribute("data-idle"));
  }, []), Bt = P.useCallback((D) => {
    typeof D == "object" && D !== null && "wide" in D && (D = J.current === "compact" ? D.compact : D.wide);
    const ye = Rc(D);
    if (ye === null) return D;
    const fe = ae.current, Ue = fe == null ? void 0 : fe.querySelector(`[data-target="${ye}"]`);
    if (!fe || !Ue)
      return Ar(`no element with data-target="${ye}"`), De.current;
    const Ae = Sl(fe, Ue, F.current), it = typeof D == "string" ? { x: 0.5, y: 0.5 } : { x: D.x ?? 0.5, y: D.y ?? 0.5 };
    return { x: Ae.x + Ae.width * it.x, y: Ae.y + Ae.height * it.y };
  }, []);
  P.useLayoutEffect(() => {
    if (!O || !T) return;
    const D = ae.current;
    T.forEach((ye) => {
      var fe;
      return (fe = D == null ? void 0 : D.querySelector(`[data-target="${ye}"]`)) == null ? void 0 : fe.setAttribute("data-hover", "");
    });
  }), P.useLayoutEffect(() => {
    w && !Vn.current && Jt(Bt(pe()));
  }, [j, C]);
  const Qn = P.useRef(0), yt = P.useRef(0), Wt = P.useCallback(() => {
    var D;
    ++Qn.current, cancelAnimationFrame(yt.current), yt.current = 0, (D = ae.current) == null || D.removeAttribute("data-settling");
  }, []), sr = P.useCallback((D = !1) => {
    var Ue, Ae, it, _t, ft;
    Wt();
    const ye = Qn.current;
    if (Ut.current = !1, h(u), he((w == null ? void 0 : w.kind) ?? "pointer"), Pe((Se) => ({ ...Se, show: !1, down: !1 })), Oe(null), (Ue = ae.current) == null || Ue.querySelectorAll("[data-hover],[data-pressed]").forEach((Se) => {
      Se.removeAttribute("data-hover"), Se.removeAttribute("data-pressed");
    }), (Ae = ae.current) == null || Ae.removeAttribute("data-mark"), (it = ae.current) == null || it.querySelectorAll("[data-scrolled]").forEach((Se) => {
      Se.scrollTop = 0, Se.removeAttribute("data-scrolled"), Pc(Se);
    }), (_t = ae.current) == null || _t.querySelectorAll("[data-scrolling]").forEach((Se) => Se.removeAttribute("data-scrolling")), (ft = z.current) == null || ft.removeAttribute("data-pressed"), on.current = null, !w) return;
    if (!D) {
      yt.current = requestAnimationFrame(() => {
        var Se;
        yt.current = 0, Jt(Bt(pe())), (Se = ke.current) == null || Se.call(ke, De.current);
      });
      return;
    }
    const fe = ae.current;
    fe == null || fe.setAttribute("data-settling", ""), yt.current = requestAnimationFrame(() => {
      const Se = { ...De.current }, Je = Bt(pe()), bt = Tr(320 + Math.hypot(Je.x - Se.x, Je.y - Se.y) * 0.7, 380, 700), Sn = performance.now(), jn = () => {
        if (Qn.current !== ye) return;
        const or = Math.min(1, (performance.now() - Sn) / bt), gt = Ai(or);
        Jt({ x: Se.x + (Je.x - Se.x) * gt, y: Se.y + (Je.y - Se.y) * gt }), or < 1 ? yt.current = requestAnimationFrame(jn) : (yt.current = 0, fe == null || fe.removeAttribute("data-settling"));
      };
      jn();
    });
  }, [C]), Fr = P.useMemo(
    () => (D) => Qf(D, {
      rootRef: ae,
      cursorRef: z,
      pos: De,
      hovered: on,
      kindRef: ze,
      keysRef: rt,
      dragging: Ut,
      autoUsed: $t,
      autoRef: ke,
      scaleRef: F,
      speed: le,
      layout: C,
      cursor: w,
      resolve: Bt,
      place: Jt,
      remeasure: lt,
      ripple: xe,
      setState: h,
      setKind: he,
      setKeys: Pe,
      setLastKeys: Oe
    }),
    [Bt, Jt, le, C]
    // eslint-disable-line react-hooks/exhaustive-deps
  );
  P.useEffect(() => {
    const D = ae.current;
    if (O || !x)
      return sr(), D.removeAttribute("data-offscreen"), h(S ?? u), Wt;
    sr();
    const ye = Ee.current;
    let fe = null, Ue = !1, Ae = !1, it = !1;
    const _t = (w == null ? void 0 : w.idle) ?? 4e3, ft = 1200;
    let Se = 0, Je = 0;
    const bt = () => {
      window.clearInterval(Se), !(!w || _t === !1) && (un.current = performance.now(), Se = window.setInterval(() => {
        var fn;
        const Le = z.current;
        if (!Le) return;
        const wt = performance.now();
        if (!cn.current) {
          dn.current === null && wt - un.current > ft && Le.setAttribute("data-idle", "");
          return;
        }
        Le.hasAttribute("data-pressed") || (fn = ae.current) != null && fn.querySelector("[data-hover]") ? un.current = wt : wt - un.current > _t && Le.setAttribute("data-idle", "");
      }, 150));
    }, Sn = () => {
      Vn.current = performance.now(), cn.current = !1, window.clearTimeout(Je);
      const Le = z.current, wt = dn.current;
      _t === !1 || !Le || wt === null || wt <= ft || (Le.setAttribute("data-idle", ""), Je = window.setTimeout(() => Le.removeAttribute("data-idle"), wt - 400));
    }, jn = () => {
      var Le;
      window.clearInterval(Se), window.clearTimeout(Je), Vn.current = 0, (Le = z.current) == null || Le.removeAttribute("data-idle");
    }, or = () => {
      window.clearInterval(Se), window.clearTimeout(Je);
      const Le = z.current, wt = () => (Le == null ? void 0 : Le.hasAttribute("data-pressed")) || D.querySelector("[data-hover]");
      if (!w || _t === !1 || !Le || Le.hasAttribute("data-idle") || wt()) return;
      const fn = (cn.current ? _t : ft) - (performance.now() - un.current);
      Je = window.setTimeout(() => {
        wt() || Le.setAttribute("data-idle", "");
      }, Math.max(0, fn));
    }, gt = () => {
      if (fe || it || !Ue || document.hidden || U === "hover" && !Ae) return;
      Wt(), w && Jt(Bt(pe())), fe = new AbortController();
      const Le = fe.signal;
      bt();
      const wt = Fr(Le);
      (async () => {
        do {
          Sn();
          try {
            await x(wt);
          } catch (fn) {
            if (fn instanceof zr) return;
            console.error("[stageshow] script error", fn), fe = null, jn();
            return;
          }
          U === "loop" && Lc() && Kf(y.current, u, De.current, w ? Bt(pe()) : null);
        } while (U === "loop" && !Le.aborted);
        U === "once" && !Le.aborted && (it = !0, or());
      })();
    }, ar = (Le = !1) => {
      jn(), fe && (fe.abort(), fe = null, it || sr(Le));
    }, ur = () => D.toggleAttribute("data-offscreen", !Ue || document.hidden);
    ur();
    const El = new IntersectionObserver(([Le]) => {
      Ue = Le.isIntersecting, ur(), Ue ? gt() : ar();
    });
    El.observe(ye);
    const $r = () => {
      ur(), document.hidden ? ar() : gt();
    };
    document.addEventListener("visibilitychange", $r);
    const Ur = () => {
      Ae = !0, gt();
    }, Br = () => {
      Ae = !1, ar(!0);
    };
    return U === "hover" && (ye.addEventListener("pointerenter", Ur), ye.addEventListener("pointerleave", Br)), () => {
      El.disconnect(), document.removeEventListener("visibilitychange", $r), ye.removeEventListener("pointerenter", Ur), ye.removeEventListener("pointerleave", Br), jn(), fe == null || fe.abort(), fe = null, ke.current = null, Wt();
    };
  }, [O, x, Fr, U, C]), P.useLayoutEffect(() => {
    var D;
    w && !O && !Ut.current && ((D = ke.current) == null || D.call(ke, De.current));
  }, [d]);
  const Nl = P.useMemo(() => ({ theme: te, palette: V, fidelity: oe, layout: C }), [te, V, oe, C]), Cl = w && (!x || !O || w.still);
  return /* @__PURE__ */ s.jsx("div", { ref: Ee, className: `ss-fit${G ? ` ${G}` : ""}`, style: { maxWidth: Ce ? void 0 : o, height: Re * j }, children: /* @__PURE__ */ s.jsxs(
    "div",
    {
      ref: ae,
      className: "ss-stage",
      "data-specimen": B || void 0,
      "data-unframed": R || void 0,
      "data-still": O || void 0,
      "data-placing": Fi || void 0,
      "data-theme": te,
      "data-palette": V,
      "data-greys": ee === "cool" ? "cool" : void 0,
      "data-fidelity": oe,
      "data-layout": C,
      style: {
        width: de,
        height: Re,
        marginLeft: mt || void 0,
        transform: `scale(${j})`,
        ...Ne,
        ...Y ? { "--ss-accent": Y, "--ss-accent-2": Y, "--ss-accent-soft": `color-mix(in srgb, ${Y} 14%, transparent)` } : null
      },
      children: [
        me && /* @__PURE__ */ s.jsx(
          "div",
          {
            className: "ss-ground",
            "aria-hidden": !0,
            style: Array.isArray(me) ? { "--ss-orb-1": me[0], "--ss-orb-2": me[1], ...me[2] ? { "--ss-orb-3": me[2] } : null } : void 0
          }
        ),
        /* @__PURE__ */ s.jsx(zc.Provider, { value: O, children: /* @__PURE__ */ s.jsx(Tc.Provider, { value: Nl, children: ge(d, qt, C) }) }),
        x && /* @__PURE__ */ s.jsx(If, { rows: [sn, Ge], at: typeof I == "string" ? I : I[C] }),
        Cl && /* @__PURE__ */ s.jsx(o0, { cursorRef: z, style: w.style, kind: re })
      ]
    }
  ) });
}
const d0 = ["var(--ss-ink-1)", "var(--ss-ink-2)", "var(--ss-ink-3)", "var(--ss-ink-4)", "var(--ss-ink-5)"];
function nt({ w: o, h: c = 6, tone: u = 3, r: x = 2, shrink: S, className: w, style: T, ...H }) {
  const A = S ?? (typeof o == "number" && o > c * 3);
  return /* @__PURE__ */ s.jsx("span", { ...H, className: `ss-bar${w ? ` ${w}` : ""}`, "data-shrink": A || void 0, style: { width: o, height: c, borderRadius: x, background: d0[u - 1], ...T } });
}
const f0 = { w: 402, h: 874, r: 64 }, wc = { a: 71, n: 2.31 }, p0 = { w: 393, h: 829, r: 42 }, h0 = { w: 412, h: 915, r: 38 }, m0 = {
  pro: { band: 3, glass: 10 },
  // Apple's photograph of the iPhone 18 Pro (its product bezel): the body runs
  // 16pt past the screen on every side; the image itself is drawn over it
  photo: { band: 0, glass: 16 },
  bezel: { band: 0, glass: 12 },
  soft: { band: 0, glass: 12.5 },
  bare: { band: 0, glass: 0 },
  silver: { band: 4, glass: 9 },
  clay: { band: 0, glass: 16 },
  outline: { band: 0, glass: 8 },
  android: { band: 2, glass: 9 }
}, v0 = {
  pro: [[13, "band"], [10, "var(--ss-phone-rim)"], [9.25, "var(--ss-phone-glass)"]],
  silver: [[13, "band"], [9, "var(--ss-phone-glass)"]],
  bezel: [[12, "var(--ss-phone-glass)"]],
  clay: [[16, "clay"], [1, "var(--ss-phone-seam)"]]
};
function y0(o, c, u, x) {
  const w = 2 / x, T = [];
  return [
    [o - u, u, 1, -1],
    [o - u, c - u, 1, 1],
    [u, c - u, -1, 1],
    [u, u, -1, -1]
  ].forEach(([A, I, V, ee], oe) => {
    for (let B = 0; B <= 32; B++) {
      const R = B / 32 * (Math.PI / 2), Q = oe % 2 === 0 ? Math.sin(R) : Math.cos(R), Y = oe % 2 === 0 ? Math.cos(R) : Math.sin(R);
      T.push(`${(A + V * u * Math.pow(Q, w)).toFixed(2)} ${(I + ee * u * Math.pow(Y, w)).toFixed(2)}`);
    }
  }), `M${T.join("L")}Z`;
}
function Ac({ width: o, frame: c = "pro", time: u = "9:41", island: x, status: S, dark: w, wallpaper: T, className: H, style: A, children: I, ...V }) {
  const ee = P.useRef(null), [oe, B] = P.useState(!0);
  P.useEffect(() => {
    var ae;
    if (c !== "photo" || !ee.current) return;
    const de = (ae = getComputedStyle(ee.current).backgroundImage.match(/url\(["']?([^"')]+)["']?\)/)) == null ? void 0 : ae[1];
    if (!de) return void B(!1);
    let Re = !0;
    const Ee = new Image();
    return Ee.onerror = () => Re && B(!1), Ee.src = de, () => {
      Re = !1;
    };
  }, [c, w]);
  const R = c === "photo" && !oe ? "pro" : c, { band: Q, glass: Y } = m0[R], { fidelity: Ne } = u0(), me = R === "android" ? h0 : R === "soft" ? p0 : f0, Me = Q + Y, ne = o / (me.w + Me * 2), G = (ve) => ve * ne, ge = P.useId().replace(/:/g, ""), C = R !== "android" && R !== "soft" ? y0(G(me.w), G(me.h), G(wc.a), wc.n) : null, ue = v0[R], J = R === "pro" || R === "photo" || R === "bezel" || R === "silver" || R === "android", pe = x ?? (J && R !== "photo"), Ce = S ?? J;
  return /* @__PURE__ */ s.jsxs(
    "div",
    {
      ...V,
      className: `ss-phone${H ? ` ${H}` : ""}`,
      "data-frame": R,
      "data-dark": w || void 0,
      style: {
        width: o,
        height: G(me.h + Me * 2),
        padding: G(Q),
        borderRadius: G(me.r + Me),
        "--ps": `${ne}px`,
        ...A
      },
      children: [
        (ue || R === "outline") && C && /* @__PURE__ */ s.jsxs("svg", { className: "ss-phone__bands", width: "100%", height: "100%", "aria-hidden": !0, children: [
          /* @__PURE__ */ s.jsxs("defs", { children: [
            /* @__PURE__ */ s.jsx("linearGradient", { id: `${ge}-band`, x1: "0.2", y1: "0", x2: "0.8", y2: "1", children: [0, 0.22, 0.48, 0.74, 1].map((ve, de) => /* @__PURE__ */ s.jsx("stop", { offset: ve, style: { stopColor: `var(--ss-phone-band-${de + 1})` } }, ve)) }),
            /* @__PURE__ */ s.jsxs("linearGradient", { id: `${ge}-clay`, x1: "0", y1: "0", x2: "0", y2: "1", children: [
              /* @__PURE__ */ s.jsx("stop", { offset: "0", style: { stopColor: "var(--ss-phone-clay-top)" } }),
              /* @__PURE__ */ s.jsx("stop", { offset: "1", style: { stopColor: "var(--ss-phone-clay-bottom)" } })
            ] }),
            R === "outline" && // Line art: a ring between 7 and 8pt out, cut from a mask so it is one hairline
            /* @__PURE__ */ s.jsxs("mask", { id: `${ge}-ring`, maskUnits: "userSpaceOnUse", x: "-50%", y: "-50%", width: "200%", height: "200%", children: [
              /* @__PURE__ */ s.jsx("path", { d: C, fill: "none", stroke: "#fff", strokeWidth: G(16) }),
              /* @__PURE__ */ s.jsx("path", { d: C, fill: "none", stroke: "#000", strokeWidth: G(16) - 2 })
            ] })
          ] }),
          /* @__PURE__ */ s.jsx("g", { transform: `translate(${G(Me)} ${G(Me)})`, strokeLinejoin: "round", children: R === "outline" ? /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
            /* @__PURE__ */ s.jsx("rect", { x: -G(9), y: -G(9), width: G(me.w + 18), height: G(me.h + 18), mask: `url(#${ge}-ring)`, style: { fill: "var(--ss-phone-line)" } }),
            /* @__PURE__ */ s.jsx("path", { d: C, fill: "none", strokeWidth: "2", style: { stroke: "var(--ss-line, rgba(0, 0, 0, 0.06))" } })
          ] }) : ue.map(([ve, de]) => /* @__PURE__ */ s.jsx(
            "path",
            {
              d: C,
              fill: "none",
              strokeWidth: G(ve * 2),
              stroke: de === "band" || de === "clay" ? `url(#${ge}-${de})` : void 0,
              style: de === "band" || de === "clay" ? void 0 : { stroke: de }
            },
            ve
          )) })
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "ss-phone__glass", style: { padding: G(Y), borderRadius: G(me.r + Y) }, children: /* @__PURE__ */ s.jsx(
          "div",
          {
            className: "ss-phone__window",
            style: {
              width: G(me.w),
              height: G(me.h),
              borderRadius: C ? void 0 : G(me.r),
              clipPath: C ? `path('${C}')` : void 0
            },
            children: /* @__PURE__ */ s.jsxs(
              "div",
              {
                className: "ss-phone__screen",
                style: { width: me.w, height: me.h, transform: `scale(${ne})`, "--ss-screen-r": `${me.r}px`, ...T ? { background: T } : null },
                children: [
                  Ce && /* @__PURE__ */ s.jsxs("div", { className: "ss-phone__status", children: [
                    /* @__PURE__ */ s.jsx("span", { className: "ss-phone__time", children: Ne === "minimal" ? /* @__PURE__ */ s.jsx("span", { className: "ss-phone__time-bar" }) : u }),
                    /* @__PURE__ */ s.jsxs("span", { className: "ss-phone__glyphs", children: [
                      /* @__PURE__ */ s.jsx(g0, {}),
                      /* @__PURE__ */ s.jsx(w0, {}),
                      /* @__PURE__ */ s.jsx(x0, {})
                    ] })
                  ] }),
                  pe && /* @__PURE__ */ s.jsx("span", { className: "ss-phone__island" }),
                  /* @__PURE__ */ s.jsx("div", { className: "ss-phone__content", "data-status": Ce || void 0, children: I }),
                  J && /* @__PURE__ */ s.jsx("span", { className: "ss-phone__home" })
                ]
              }
            )
          }
        ) }),
        R === "photo" && // The bezel image is 450 × 920pt with the screen at (24, 23): laid over
        // the body so its cut-out frames the screen exactly
        /* @__PURE__ */ s.jsx("span", { ref: ee, className: "ss-phone__photo", style: { left: G(-8), top: G(-7), width: G(450), height: G(920) } })
      ]
    }
  );
}
function g0() {
  return /* @__PURE__ */ s.jsx("svg", { viewBox: "0 0 20.33 13.67", width: "20.33", height: "13.67", className: "ss-phone__glyph ss-phone__signal", children: [6.33, 8.67, 11, 13.67].map((o, c) => /* @__PURE__ */ s.jsx("rect", { x: c * 5.667, y: 13.67 - o, width: 3.333, height: o, rx: 1.667, fill: "currentColor" }, c)) });
}
function w0() {
  return /* @__PURE__ */ s.jsx("svg", { viewBox: "0 0 19.33 14.33", width: "19.33", height: "14.33", className: "ss-phone__glyph ss-phone__wifi", children: /* @__PURE__ */ s.jsx("path", { fillRule: "evenodd", fill: "currentColor", d: "M0.415933 5.54283C0.902185 6.04412 1.66017 5.95818 2.27513 5.41393C4.30595 3.58064 6.83731 2.63535 9.66901 2.63535C12.5007 2.63535 15.0464 3.60928 17.0629 5.41393C17.6636 5.97251 18.4215 6.0298 18.9221 5.54283C19.4226 5.02722 19.4942 4.2538 18.9793 3.70954C16.8341 1.51819 13.3302 0 9.66901 0C6.00783 0 2.48965 1.53251 0.358727 3.72387C-0.156127 4.2538 -0.0989213 5.02722 0.415933 5.55715L0.415933 5.54283ZM3.94841 9.13779C4.50617 9.68205 5.22124 9.62476 5.85051 9.10915C6.88022 8.29276 8.25316 7.73418 9.66901 7.7485C11.0706 7.7485 12.4435 8.29276 13.4875 9.12347C14.1168 9.63908 14.8605 9.66773 15.4039 9.12347C15.9331 8.57921 16.0189 7.7485 15.4611 7.23289C14.0739 5.98683 11.9859 5.11315 9.68332 5.11315C7.38077 5.11315 5.27845 5.98683 3.9055 7.23289C3.41925 7.69121 3.31914 8.47896 3.96271 9.13779L3.94841 9.13779ZM8.72511 13.8929C9.34008 14.4801 9.98365 14.4801 10.5986 13.8929L11.757 12.7757C12.372 12.1742 12.5007 11.4151 11.7999 10.8995C11.2136 10.4841 10.4699 10.212 9.66901 10.212C8.86813 10.212 8.11015 10.4841 7.53809 10.9138C6.83731 11.4151 6.98033 12.1885 7.59529 12.7757L8.73942 13.8929L8.72511 13.8929Z" }) });
}
function x0() {
  return /* @__PURE__ */ s.jsxs("svg", { viewBox: "0 0 29.33 13.67", width: "29.33", height: "13.67", className: "ss-phone__glyph ss-phone__battery", children: [
    /* @__PURE__ */ s.jsx("path", { fill: "currentColor", d: "M0 6.4C0 4.15979 0 3.03969 0.435974 2.18404C0.819467 1.43139 1.43139 0.819467 2.18404 0.435974C3.03969 0 4.15979 0 6.4 0L19.933 0C22.1732 0 23.2933 0 24.149 0.435974C24.9016 0.819467 25.5135 1.43139 25.897 2.18404C26.333 3.03969 26.333 4.15979 26.333 6.4L26.333 7.26666C26.333 9.50687 26.333 10.627 25.897 11.4826C25.5135 12.2353 24.9016 12.8472 24.149 13.2307C23.2933 13.6667 22.1732 13.6667 19.933 13.6667L6.4 13.6667C4.15979 13.6667 3.03969 13.6667 2.18404 13.2307C1.43139 12.8472 0.819467 12.2353 0.435974 11.4826C0 10.627 0 9.50687 0 7.26666L0 6.4Z" }),
    /* @__PURE__ */ s.jsx("path", { fillRule: "evenodd", fill: "currentColor", transform: "translate(27.33 4.33)", d: "M0 0L0 5C0.601505 4.8625 2 3.75 2 2.5C2 1.25 0.601505 0.1375 0 0Z" })
  ] });
}
const k0 = new URL(
  /* @vite-ignore */
  ["..", "..", "assets", "icons", ""].join("/"),
  import.meta.url
).href, S0 = (o) => ({ "--src": `url(${k0}${o}.svg)` });
function Lo({ icon: o, size: c, badge: u, who: x = "S", color: S }) {
  const w = _c(o);
  return /* @__PURE__ */ s.jsxs("span", { className: "cl-tile", style: { width: c, height: c, borderRadius: c * 0.3 }, children: [
    /* @__PURE__ */ s.jsx("span", { className: "cl-art", style: { width: c * 0.66, height: c * 0.66 }, dangerouslySetInnerHTML: { __html: w } }),
    u !== void 0 && /* @__PURE__ */ s.jsx("span", { className: "cl-who", "data-on": u || void 0, style: S ? { background: S } : void 0, children: x })
  ] });
}
async function j0(o) {
  await o.wait(700), o.mark("claim"), await o.click({ at: "claim", x: 0.64, y: 0.6 }), o.put({ claimed: !0 }), await o.wait(380), o.mark("badge"), await o.set({ badge: !0 }), await o.wait(1600), await o.set({ done: !0 });
}
const N0 = [
  [92, 58],
  [76, 64],
  [104, 52],
  [84, 60],
  [96, 48],
  [70, 56],
  [88, 62],
  [100, 50]
], C0 = [
  { icon: "bowl", title: "Breakfast", time: "7:30 AM", who: ["A", "var(--teal)"] },
  { icon: "walk", title: "Morning walk", time: "8:00 AM", who: ["A", "var(--teal)"] },
  { icon: "tree", title: "Afternoon potty", time: "2:00 PM" },
  { icon: "walk", title: "Evening walk", time: "5:30 PM" },
  { icon: "bowl", title: "Dinner", time: "6:00 PM", who: ["J", "var(--pink)"] },
  { icon: "pill", title: "Medication", time: "6:00 PM" }
];
function E0({ badge: o }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "cl-screen", children: [
    /* @__PURE__ */ s.jsx("div", { className: "cl-screen__title", children: "Tomorrow" }),
    /* @__PURE__ */ s.jsx("div", { className: "cl-grid", children: C0.map((c) => {
      var x, S;
      const u = c.title === "Evening walk";
      return /* @__PURE__ */ s.jsxs("div", { className: "cl-task", children: [
        /* @__PURE__ */ s.jsx(Lo, { icon: c.icon, size: 40, badge: u ? o : c.who ? !0 : void 0, who: (x = c.who) == null ? void 0 : x[0], color: (S = c.who) == null ? void 0 : S[1] }),
        /* @__PURE__ */ s.jsx("div", { className: "cl-card__title", children: c.title }),
        /* @__PURE__ */ s.jsx("div", { className: "cl-card__sub", children: c.time })
      ] }, c.title);
    }) })
  ] });
}
function _0({ width: o = 412, height: c = 342 }) {
  const u = o >= 640, x = 260;
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { claimed: !1, badge: !1, done: !1 },
      poster: { claimed: !0, badge: !0, done: !0 },
      play: "once",
      script: j0,
      cursor: { at: { x: o - 80, y: c - 40 }, style: "touch" },
      className: `mw-claim${o < 446 ? " is-narrow" : ""}${u ? " is-wide" : ""}`,
      children: (S) => /* @__PURE__ */ s.jsx(M0, { s: S, width: o, wide: u, pw: x })
    }
  );
}
function M0({ s: o, width: c, wide: u, pw: x }) {
  const [S, w] = jl({ claimed: o.claimed, badge: o.badge }), T = P.useRef(0);
  P.useEffect(() => () => window.clearTimeout(T.current), []);
  const H = (A) => {
    if (window.clearTimeout(T.current), S.claimed) return A.target.closest(".cl-release") ? w(() => ({ claimed: !1, badge: !1 })) : void 0;
    w(() => ({ claimed: !0, badge: !1 })), T.current = window.setTimeout(() => w(() => ({ claimed: !0, badge: !0 })), 380);
  };
  return /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
    /* @__PURE__ */ s.jsxs("div", { className: "cl-sheet", style: c < 446 ? { top: 36 } : u ? { right: x - 76 } : void 0, children: [
      /* @__PURE__ */ s.jsxs("div", { className: "cl-head", children: [
        /* @__PURE__ */ s.jsx(Lo, { icon: "walk", size: 50 }),
        /* @__PURE__ */ s.jsxs("div", { children: [
          /* @__PURE__ */ s.jsx("b", { children: "5:30 PM" }),
          /* @__PURE__ */ s.jsx("small", { children: "Tomorrow" })
        ] })
      ] }),
      /* @__PURE__ */ s.jsxs("div", { className: "cl-morph", "data-claimed": S.claimed || void 0, "data-target": "claim", "data-live": o.done || void 0, onClick: o.done ? H : void 0, children: [
        /* @__PURE__ */ s.jsxs("span", { className: "cl-morph__do", children: [
          /* @__PURE__ */ s.jsx("i", { className: "i", style: S0("hand") }),
          "I’ll do it"
        ] }),
        /* @__PURE__ */ s.jsxs("span", { className: "cl-morph__on", children: [
          /* @__PURE__ */ s.jsx("span", { className: "cl-avatar", children: "S" }),
          /* @__PURE__ */ s.jsx("b", { children: "You’re on it" }),
          /* @__PURE__ */ s.jsx("span", { className: "cl-release", children: c < 446 ? "Undo" : "I can’t anymore" })
        ] })
      ] }),
      /* @__PURE__ */ s.jsx("div", { className: "cl-history", children: N0.map(([A, I], V) => /* @__PURE__ */ s.jsxs("div", { className: "cl-history__row", children: [
        /* @__PURE__ */ s.jsx("span", { className: "cl-history__dot" }),
        /* @__PURE__ */ s.jsx(nt, { w: A, h: 10, r: 5, tone: 3 }),
        /* @__PURE__ */ s.jsx(nt, { w: I, h: 10, r: 5, tone: 2 })
      ] }, V)) })
    ] }),
    u ? /* @__PURE__ */ s.jsx(Ac, { width: x, className: "cl-phone", wallpaper: "#f6f4f1", style: { right: -36 }, children: /* @__PURE__ */ s.jsx(E0, { badge: S.badge }) }) : /* @__PURE__ */ s.jsxs("div", { className: "cl-card", children: [
      /* @__PURE__ */ s.jsx(Lo, { icon: "walk", size: 40, badge: S.badge }),
      /* @__PURE__ */ s.jsx("div", { className: "cl-card__title", children: "Evening walk" }),
      /* @__PURE__ */ s.jsx("div", { className: "cl-card__sub", children: "5:30 PM" })
    ] })
  ] });
}
function ir({ delay: o = 0, children: c, ...u }) {
  const x = Ii(), [S, w] = P.useState(c);
  return P.useEffect(() => {
    if (!o || x) return w(c);
    const T = setTimeout(() => w(c), o);
    return () => clearTimeout(T);
  }, [c, o, x]), /* @__PURE__ */ s.jsx(R0, { ...u, children: o && !x ? S : c });
}
function R0({
  children: o,
  stagger: c = 45,
  variant: u = "roll",
  align: x,
  className: S,
  style: w
}) {
  const T = Ii(), [H, A] = P.useState({ text: o, head: 0, tail: 0, old: "", key: 0, numeric: !0 }), I = P.useRef(null), V = P.useRef(null), ee = P.useRef(null), oe = () => {
    if (!V.current || !I.current) return 0;
    const U = parseFloat(getComputedStyle(I.current).height), C = U > 0 ? I.current.getBoundingClientRect().height / U : 1;
    return V.current.getBoundingClientRect().width / (C || 1);
  }, [B, R] = P.useState(x ?? "start");
  P.useLayoutEffect(() => {
    if (x) return R(x);
    const U = V.current;
    if (!(U != null && U.parentElement)) return;
    let C = U;
    for (; C.parentElement && C.parentElement.childElementCount === 1 && Math.abs(C.parentElement.getBoundingClientRect().width - C.getBoundingClientRect().width) < 1; ) C = C.parentElement;
    const ue = C.parentElement;
    if (!ue) return;
    const J = getComputedStyle(ue), pe = /flex/.test(J.display) && J.flexDirection.startsWith("row"), Ce = () => {
      const de = C.previousElementSibling, Re = C.getBoundingClientRect(), Ee = ue.getBoundingClientRect(), ae = Math.abs(Ee.right - parseFloat(J.paddingRight) - parseFloat(J.borderRightWidth) - Re.right) < 1, z = de ? Re.left - de.getBoundingClientRect().right - (parseFloat(J.columnGap) || 0) : 0;
      return ae && z > 1;
    }, ve = /right|end/.test(getComputedStyle(U).textAlign) || pe && C === ue.lastElementChild && (/space-between|flex-end|^end/.test(J.justifyContent) || Ce());
    R(ve ? "end" : "start");
  }, [x]), P.useEffect(() => {
    if (T) {
      A({ text: o, head: 0, tail: 0, old: "", key: 0, numeric: !0 });
      return;
    }
    if (H.text === o) return;
    const U = H.text, C = o;
    let ue = 0;
    for (; ue < U.length && ue < C.length && U[ue] === C[ue]; ) ue++;
    let J = 0;
    for (; J < U.length - ue && J < C.length - ue && U[U.length - 1 - J] === C[C.length - 1 - J]; ) J++;
    const pe = /^[\d.,$€£%+\-−\s]*$/.test(U.slice(ue, U.length - J) + C.slice(ue, C.length - J));
    if (!pe) {
      const de = (Re) => Re === void 0 || /\s/.test(Re);
      for (; ue > 0 && !de(C[ue - 1]) && !de(C[ue]); ) ue--;
      for (; J > 0 && !de(C[C.length - J - 1]) && !de(C[C.length - J]); ) J--;
    }
    const Ce = H.key + 1;
    ee.current = oe(), A({ text: C, head: ue, tail: J, old: U.slice(ue, U.length - J), key: Ce, numeric: pe });
    const ve = setTimeout(() => A((de) => de.key === Ce ? { ...de, old: "" } : de), 700);
    return () => clearTimeout(ve);
  }, [o, T]), P.useLayoutEffect(() => {
    const U = I.current, C = U == null ? void 0 : U.querySelector("[data-live]"), ue = U == null ? void 0 : U.querySelector("[data-out]");
    if (!U || !C) return;
    const J = (ae) => parseFloat(getComputedStyle(ae).width) || 0, pe = J(C);
    if (T || H.key === 0) {
      U.style.transition = "none", U.style.width = `${pe}px`, ee.current = null;
      return;
    }
    const Ce = oe() - J(U), ve = ee.current;
    ee.current = null;
    const de = ve === null ? ue ? J(ue) : 0 : Math.max(0, ve - Ce);
    if (U.style.transition = "none", U.style.width = `${de}px`, U.offsetWidth, U.style.transition = "", u === "fade") {
      U.style.width = `${pe}px`;
      return;
    }
    const Re = Math.max(pe, de, ue ? J(ue) : 0);
    if (U.style.width = `${Re}px`, Re === pe) return;
    const Ee = setTimeout(() => U.style.width = `${pe}px`, 360);
    return () => clearTimeout(Ee);
  }, [H.key, T, T ? o : void 0]);
  const { text: Q, head: Y, tail: Ne, old: me, key: Me, numeric: ne } = T ? { text: o, head: 0, tail: 0, old: "", key: 0, numeric: !0 } : H, G = Q.slice(Y, Q.length - Ne), ge = ne ? G.split("") : G.split(new RegExp("(?<=\\s)"));
  return /* @__PURE__ */ s.jsxs("span", { ref: V, className: `ss-roll${S ? ` ${S}` : ""}`, "data-variant": u, "data-align": B, style: w, children: [
    Q.slice(0, Y),
    /* @__PURE__ */ s.jsxs("span", { ref: I, className: "ss-roll__mid", children: [
      me && /* @__PURE__ */ s.jsx("span", { className: "ss-roll__item", "data-out": !0, children: me }, `o${Me}`),
      /* @__PURE__ */ s.jsx("span", { className: "ss-roll__item", "data-live": !0, children: Me > 0 && u === "fade" ? /* @__PURE__ */ s.jsx("span", { className: "ss-roll__char", children: G }) : Me > 0 ? ge.map((U, C) => /* @__PURE__ */ s.jsx("span", { className: "ss-roll__char", style: { animationDelay: `${C * c}ms` }, children: U }, C)) : G }, `n${Me}`)
    ] }),
    Q.slice(Q.length - Ne)
  ] });
}
async function P0(o) {
  await o.wait(800), o.mark("reveal"), await o.click("eye"), await o.set({ shown: !0 }), await o.wait(1600), await o.set({ done: !0 });
}
function Co({ icon: o, label: c, children: u, action: x }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "gi-row", children: [
    /* @__PURE__ */ s.jsx(Ve, { name: o, className: "gi-icon" }),
    /* @__PURE__ */ s.jsxs("div", { className: "gi-text", children: [
      /* @__PURE__ */ s.jsx("div", { className: "gi-label", children: c }),
      /* @__PURE__ */ s.jsx("div", { className: "gi-value", children: u })
    ] }),
    x
  ] });
}
function L0({ width: o = 300, height: c = 342 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { shown: !1, done: !1 },
      poster: { shown: !0, done: !0 },
      play: "once",
      script: P0,
      cursor: { at: { x: o - 40, y: c - 40 }, style: "touch" },
      className: "mw-gettingin",
      children: (u) => /* @__PURE__ */ s.jsx(T0, { s: u })
    }
  );
}
function T0({ s: o }) {
  const [c, u] = jl(o.shown);
  return /* @__PURE__ */ s.jsxs("div", { className: "gi-card", "data-live": o.done || void 0, children: [
    /* @__PURE__ */ s.jsx(Co, { icon: "map-pin", label: "Address", action: /* @__PURE__ */ s.jsx("span", { className: "gi-act", children: /* @__PURE__ */ s.jsx(Ve, { name: "copy" }) }), children: "418 Juniper St, Apt 3" }),
    /* @__PURE__ */ s.jsx(
      Co,
      {
        icon: "lock",
        label: "Lockbox code",
        action: /* @__PURE__ */ s.jsxs("span", { className: "gi-act gi-eye", "data-target": "eye", "data-shown": c || void 0, onClick: o.done ? () => u((x) => !x) : void 0, children: [
          /* @__PURE__ */ s.jsx(Ve, { name: "eye", className: "gi-eye__open" }),
          /* @__PURE__ */ s.jsx(Ve, { name: "eye-off", className: "gi-eye__off" })
        ] }),
        children: /* @__PURE__ */ s.jsx("span", { className: "gi-code", children: /* @__PURE__ */ s.jsx(ir, { children: c ? "1934" : "••••" }) })
      }
    ),
    /* @__PURE__ */ s.jsx(Co, { icon: "wifi", label: "Wi‑Fi", children: "Juniper Guest" }),
    /* @__PURE__ */ s.jsxs("div", { className: "gi-row", children: [
      /* @__PURE__ */ s.jsx(Ve, { name: "note", className: "gi-icon" }),
      /* @__PURE__ */ s.jsxs("div", { className: "gi-text gi-filler", children: [
        /* @__PURE__ */ s.jsx(nt, { w: 46, h: 10, r: 5, tone: 3 }),
        /* @__PURE__ */ s.jsx(nt, { w: 150, h: 10, r: 5, tone: 2 }),
        /* @__PURE__ */ s.jsx(nt, { w: 110, h: 10, r: 5, tone: 2 })
      ] })
    ] })
  ] });
}
const z0 = "012345678901234567890123456789".split(""), zi = 10, A0 = (o) => {
  const c = /^(.*\d)(\s*)([^\d\s.,]+)$/.exec(o);
  return c ? { head: c[1], space: c[2].length > 0, unit: c[3] } : { head: o, space: !1, unit: "" };
}, xc = (o) => {
  const c = [];
  for (let u = o.length - 1; u >= 0; u--) {
    const x = o[u];
    x >= "0" && x <= "9" && c.push(Number(x));
  }
  return c;
};
function O0({ value: o, format: c = (H) => Math.round(H).toLocaleString("en-US"), duration: u = 700, stagger: x = 45, className: S, style: w, ...T }) {
  const H = Ii(), A = P.useRef(null), I = c(o), { head: V, space: ee, unit: oe } = A0(I), B = V.split(""), R = xc(I), [Q, Y] = P.useState(() => R.map((ne) => zi + ne)), Ne = P.useRef({ text: I, value: o, idx: Q });
  Ne.current.idx = Q;
  const me = P.useRef(!1);
  P.useLayoutEffect(() => {
    const ne = A.current;
    if (!ne) return;
    const G = Ne.current;
    if (G.text === I) return;
    const ge = H || u <= 0 || !!ne.closest("[data-instant], [data-offscreen]"), U = xc(G.text), C = o >= G.value, ue = R.map((J, pe) => {
      const Ce = U[pe], ve = G.idx[pe];
      return Ce === void 0 || ve === void 0 || ge ? zi + J : Ce === J ? ve : C ? ve + (J - Ce + 10) % 10 : ve - (Ce - J + 10) % 10;
    });
    if (ne.toggleAttribute("data-snap", ge), !ge) {
      for (const J of Array.from(ne.querySelectorAll(".ss-count__strip"))) getComputedStyle(J).transform;
      ne.setAttribute("data-rolling", "");
    }
    Ne.current = { text: I, value: o, idx: ue }, Y(ue);
  }, [I, o, H, u]), P.useEffect(() => {
    const ne = A.current;
    if (!ne || !ne.hasAttribute("data-rolling")) return;
    const G = window.setTimeout(() => {
      ne.setAttribute("data-snap", ""), me.current = !0;
      const ge = R.map((U) => zi + U);
      Ne.current.idx = ge, Y(ge), ne.removeAttribute("data-rolling");
    }, u + x * R.length + 60);
    return () => window.clearTimeout(G);
  }, [Q]), P.useLayoutEffect(() => {
    const ne = A.current;
    if (!(!ne || !me.current)) {
      me.current = !1;
      for (const G of Array.from(ne.querySelectorAll(".ss-count__strip"))) getComputedStyle(G).transform;
      ne.removeAttribute("data-snap");
    }
  }, [Q]);
  let Me = R.length;
  return /* @__PURE__ */ s.jsxs("span", { ...T, ref: A, className: `ss-count${S ? ` ${S}` : ""}`, style: w, "aria-label": I, children: [
    B.map((ne, G) => {
      if (ne < "0" || ne > "9") return /* @__PURE__ */ s.jsx("span", { className: "ss-count__char", "aria-hidden": !0, children: ne }, `s${G}-${ne}`);
      const ge = --Me, U = Q[ge] ?? zi + Number(ne);
      return /* @__PURE__ */ s.jsx("span", { className: "ss-count__digit", "data-crop": !0, "aria-hidden": !0, children: /* @__PURE__ */ s.jsx(
        "span",
        {
          className: "ss-count__strip",
          style: { transform: `translateY(${-U}em)`, transitionDuration: `${u}ms`, transitionDelay: `${ge * x}ms` },
          children: z0.map((C, ue) => /* @__PURE__ */ s.jsx("span", { children: C }, ue))
        }
      ) }, `d${ge}`);
    }),
    oe && /* @__PURE__ */ s.jsx("span", { className: "ss-count__unit", "data-space": ee || void 0, "aria-hidden": !0, children: oe })
  ] });
}
async function D0(o) {
  await o.wait(800), o.mark("tick"), await o.click("box"), await o.set({ done: !0 }), await o.wait(1800);
}
const I0 = new URL(
  /* @vite-ignore */
  ["..", "..", "assets", ""].join("/"),
  import.meta.url
).href, F0 = ["app-icon.png", "cal", "ios/photos.png", "ios/maps.png", "ios/messages.png", "ios/health.png", "ios/reminders.png", "ios/safari.png"], $0 = 338;
function U0({ width: o = 350, height: c = 342 }) {
  const u = Math.min(300, o - 56);
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { done: !1 },
      poster: { done: !0 },
      play: "once",
      script: D0,
      cursor: { at: { x: o - 40, y: c - 30 }, style: "touch" },
      className: "mw-home",
      children: (x) => /* @__PURE__ */ s.jsx(Ac, { width: u, className: "hm-phone", wallpaper: "linear-gradient(170deg, #fdf3e7 0%, #fbe3d1 55%, #f5d3c2 100%)", style: { left: (o - u) / 2 }, children: /* @__PURE__ */ s.jsxs("div", { className: "hm-screen", style: { width: $0 }, children: [
        /* @__PURE__ */ s.jsxs("div", { className: "hm-widget", children: [
          /* @__PURE__ */ s.jsxs("div", { className: "hm-head", children: [
            /* @__PURE__ */ s.jsx(Ve, { name: "dog-fill", className: "hm-dog" }),
            /* @__PURE__ */ s.jsx("span", { children: "Marlow" }),
            /* @__PURE__ */ s.jsxs("span", { className: "hm-count", children: [
              /* @__PURE__ */ s.jsx(O0, { value: x.done ? 3 : 2 }),
              "/6"
            ] })
          ] }),
          /* @__PURE__ */ s.jsxs("div", { className: "hm-rows", children: [
            /* @__PURE__ */ s.jsxs("div", { className: "hm-row", "data-done": x.done || void 0, children: [
              /* @__PURE__ */ s.jsx("span", { className: "hm-tile", children: /* @__PURE__ */ s.jsx(Dr, { name: "drop" }) }),
              /* @__PURE__ */ s.jsxs("div", { className: "hm-text", children: [
                /* @__PURE__ */ s.jsx("b", { children: "Fresh water" }),
                /* @__PURE__ */ s.jsxs("small", { children: [
                  /* @__PURE__ */ s.jsx("span", { className: "hm-check", children: /* @__PURE__ */ s.jsx(Ve, { name: "check-circle" }) }),
                  /* @__PURE__ */ s.jsx(ir, { children: x.done ? "Done at 8:15 AM" : "8:15 AM" })
                ] })
              ] }),
              /* @__PURE__ */ s.jsx("span", { className: "hm-box", "data-target": "box", children: /* @__PURE__ */ s.jsx("svg", { viewBox: "0 0 24 24", "aria-hidden": !0, children: /* @__PURE__ */ s.jsx("path", { pathLength: "1", d: "M5 12.5L9.6 17L19 7.5" }) }) })
            ] }),
            /* @__PURE__ */ s.jsxs("div", { className: "hm-row", children: [
              /* @__PURE__ */ s.jsx("span", { className: "hm-tile", children: /* @__PURE__ */ s.jsx(Dr, { name: "ball" }) }),
              /* @__PURE__ */ s.jsxs("div", { className: "hm-text", children: [
                /* @__PURE__ */ s.jsx("b", { children: "Park time" }),
                /* @__PURE__ */ s.jsx("small", { children: "12:00 PM" })
              ] }),
              /* @__PURE__ */ s.jsx("span", { className: "hm-box" })
            ] })
          ] })
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "hm-grid", children: F0.map(
          (S) => S === "cal" ? /* @__PURE__ */ s.jsxs("span", { className: "hm-app", "data-dim": !0, children: [
            /* @__PURE__ */ s.jsxs("span", { className: "hm-icon hm-cal", children: [
              /* @__PURE__ */ s.jsx("small", { children: "Fri" }),
              /* @__PURE__ */ s.jsx("b", { children: "11" })
            ] }),
            /* @__PURE__ */ s.jsx("i", {})
          ] }, S) : /* @__PURE__ */ s.jsxs("span", { className: "hm-app", "data-dim": S !== "app-icon.png" || void 0, children: [
            /* @__PURE__ */ s.jsx("img", { className: "hm-icon", src: I0 + S, alt: "" }),
            /* @__PURE__ */ s.jsx("i", {})
          ] }, S)
        ) })
      ] }) })
    }
  );
}
const Or = 4;
async function B0(o) {
  await o.wait(900), o.mark("swipe");
  for (let c = 0; c < Or - 1; c++) {
    const u = o.rect("top"), x = u.y + u.height * 0.55, S = u.x + u.width * 0.78;
    await o.move({ x: S, y: x }), await o.wait(160), await o.drag({ x: S - 6, y: x }, (w) => o.put({ dx: w.x - S }), { duration: 160 }), await o.set({ page: c + 1, dx: 0 }), await o.wait(c < Or - 2 ? 900 : 300);
  }
  await o.set({ done: !0 }), await o.wait(1200);
}
function W0() {
  return /* @__PURE__ */ s.jsxs("svg", { className: "mt-park", viewBox: "0 0 340 180", preserveAspectRatio: "xMidYMax slice", "aria-hidden": !0, children: [
    /* @__PURE__ */ s.jsx("rect", { width: "340", height: "180", fill: "#DDF0FF" }),
    /* @__PURE__ */ s.jsx("circle", { cx: "292", cy: "34", r: "16", fill: "#FFE07A" }),
    /* @__PURE__ */ s.jsx("ellipse", { cx: "60", cy: "44", rx: "26", ry: "9", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("ellipse", { cx: "78", cy: "38", rx: "16", ry: "9", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("ellipse", { cx: "214", cy: "28", rx: "20", ry: "7", fill: "#fff" }),
    /* @__PURE__ */ s.jsx("path", { d: "M0 118C60 92 120 96 180 112S290 100 340 92V180H0Z", fill: "#A9DB7A" }),
    /* @__PURE__ */ s.jsx("path", { d: "M0 146C80 128 150 130 210 140S300 134 340 128V180H0Z", fill: "#7CC75C" }),
    /* @__PURE__ */ s.jsxs("g", { stroke: "#5DAA45", strokeWidth: "2", strokeLinecap: "round", fill: "none", children: [
      /* @__PURE__ */ s.jsx("path", { d: "M28 160l-3-7M31 160l1-8M34 160l4-6" }),
      /* @__PURE__ */ s.jsx("path", { d: "M118 168l-3-7M121 168l1-8M124 168l4-6" }),
      /* @__PURE__ */ s.jsx("path", { d: "M248 162l-3-7M251 162l1-8M254 162l4-6" }),
      /* @__PURE__ */ s.jsx("path", { d: "M312 170l-3-7M315 170l1-8M318 170l4-6" })
    ] })
  ] });
}
function H0() {
  const o = P.useRef(null);
  return P.useEffect(() => {
    const c = o.current;
    if (!c) return;
    c.innerHTML = "";
    const u = document.createElement("div");
    u.style.cssText = "position:fixed;left:-9999px;top:0;width:84px;visibility:hidden;pointer-events:none", document.body.appendChild(u);
    const x = Cf(u);
    let S = !0;
    return requestAnimationFrame(() => requestAnimationFrame(() => {
      x.setRunning(!1);
      const w = u.querySelector("svg");
      if (S && w) {
        for (const H of w.querySelectorAll("*")) {
          const A = getComputedStyle(H);
          for (const I of ["fill", "stroke", "stroke-width", "opacity", "display"]) H.style.setProperty(I, A.getPropertyValue(I));
        }
        w.removeAttribute("class");
        const T = new Image();
        T.alt = "", T.src = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(new XMLSerializer().serializeToString(w)), c.appendChild(T);
      }
      u.remove();
    })), () => {
      S = !1, x.setRunning(!1), u.remove();
    };
  }, []), /* @__PURE__ */ s.jsx("div", { className: "mt-dog", ref: o });
}
const V0 = [
  ["bowl", "Breakfast", "7:30 AM"],
  ["walk", "Walk", "8:00 AM"],
  ["tree", "Midday potty", "2:00 PM"],
  ["bowl", "Dinner", "6:00 PM"],
  ["tree", "Bedtime potty", "10:00 PM"]
];
function Q0({ width: o = 480, height: c = 342 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { page: 0, dx: 0, done: !1 },
      poster: { page: Or - 1, dx: 0, done: !0 },
      play: "once",
      script: B0,
      cursor: { at: { x: o - 40, y: c - 30 }, style: "touch" },
      className: "mw-meet",
      children: (u) => /* @__PURE__ */ s.jsx(K0, { s: u, width: o })
    }
  );
}
function Hn({ icon: o, label: c, value: u }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "mt-kv", children: [
    /* @__PURE__ */ s.jsx(Ve, { name: o }),
    /* @__PURE__ */ s.jsxs("div", { children: [
      /* @__PURE__ */ s.jsx("small", { children: c }),
      /* @__PURE__ */ s.jsx("span", { children: u })
    ] })
  ] });
}
function K0({ s: o, width: c }) {
  const [u, x] = P.useState(null), S = P.useRef(null), w = u ?? { page: o.page, dx: o.dx, held: o.dx !== 0 }, T = o.done, H = (B) => x({ page: (B + Or) % Or, dx: 0, held: !1 }), A = (B) => {
    if (T) {
      S.current = { x: B.clientX, id: B.pointerId, moved: !1, dx: 0 };
      try {
        B.currentTarget.setPointerCapture(B.pointerId);
      } catch {
      }
    }
  }, I = (B) => {
    const R = S.current;
    if (!R || R.id !== B.pointerId) return;
    const Q = B.currentTarget.getBoundingClientRect(), Y = (B.clientX - R.x) * c / Q.width;
    Math.abs(Y) > 4 && (R.moved = !0), R.dx = Y, x({ page: w.page, dx: Y, held: !0 });
  }, V = (B) => {
    const R = S.current;
    if (!(!R || R.id !== B.pointerId)) {
      if (S.current = null, !R.moved) return H(w.page + 1);
      R.dx < -60 ? H(w.page + 1) : R.dx > 60 && w.page > 0 ? H(w.page - 1) : x({ page: w.page, dx: 0, held: !1 });
    }
  }, ee = (B) => {
    const R = { zIndex: Or - B };
    if (B < w.page) return { ...R, transform: `translateX(${-c - 120}px) rotate(-6deg)` };
    if (B === w.page) return { ...R, transform: `translateX(${w.dx}px) rotate(${w.dx / 40}deg)` };
    const Q = Math.min(B - w.page, 2);
    return { ...R, transform: `translateY(${8 * Q}px) scale(${1 - 2 * (12 + 12 * Q) / (c - 68)})` };
  }, oe = (B, R) => ({
    className: "mt-card",
    style: { ...ee(B), "--band": R },
    "data-throw": B < w.page || void 0,
    "data-held": B === w.page && w.held || void 0,
    "data-target": B === w.page ? "top" : void 0
  });
  return /* @__PURE__ */ s.jsxs("div", { className: "mt-stack", "data-live": T || void 0, onPointerDown: A, onPointerMove: I, onPointerUp: V, onPointerCancel: V, children: [
    /* @__PURE__ */ s.jsxs("div", { ...oe(0, "var(--orange-shade)"), children: [
      /* @__PURE__ */ s.jsxs("div", { className: "mt-band", children: [
        /* @__PURE__ */ s.jsx("span", { className: "mt-title", children: "This is Max!" }),
        /* @__PURE__ */ s.jsx(Ve, { name: "paw", className: "mt-mark" })
      ] }),
      /* @__PURE__ */ s.jsxs("div", { className: "mt-body", children: [
        /* @__PURE__ */ s.jsxs("div", { className: "mt-photo", children: [
          /* @__PURE__ */ s.jsx(W0, {}),
          /* @__PURE__ */ s.jsx(H0, {})
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "mt-about", children: "A 3-year-old cocker spaniel and a gentle soul who greets everyone." })
      ] }),
      /* @__PURE__ */ s.jsx("div", { className: "mt-pill", children: "1 of 4" })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { ...oe(1, "var(--blue)"), children: [
      /* @__PURE__ */ s.jsxs("div", { className: "mt-band", children: [
        /* @__PURE__ */ s.jsx("span", { className: "mt-title", children: "Here’s the routine" }),
        /* @__PURE__ */ s.jsx(Ve, { name: "clock", className: "mt-mark" })
      ] }),
      /* @__PURE__ */ s.jsx("div", { className: "mt-body", children: V0.map(([B, R, Q]) => /* @__PURE__ */ s.jsxs("div", { className: "mt-row", children: [
        /* @__PURE__ */ s.jsx("span", { className: "mt-tile", children: /* @__PURE__ */ s.jsx(Dr, { name: B }) }),
        /* @__PURE__ */ s.jsx("b", { children: R }),
        /* @__PURE__ */ s.jsx("span", { children: Q })
      ] }, R)) }),
      /* @__PURE__ */ s.jsx("div", { className: "mt-pill", children: "2 of 4" })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { ...oe(2, "var(--purple)"), children: [
      /* @__PURE__ */ s.jsxs("div", { className: "mt-band", children: [
        /* @__PURE__ */ s.jsx("span", { className: "mt-title", children: "The most important stuff" }),
        /* @__PURE__ */ s.jsx(Ve, { name: "star", className: "mt-mark" })
      ] }),
      /* @__PURE__ */ s.jsxs("div", { className: "mt-body mt-list", children: [
        /* @__PURE__ */ s.jsx(Hn, { icon: "skull", label: "Never feed me", value: "Grapes, raisins, chocolate" }),
        /* @__PURE__ */ s.jsx(Hn, { icon: "first-aid", label: "Medical notes", value: "Allergy pill with breakfast" }),
        /* @__PURE__ */ s.jsx(Hn, { icon: "paw", label: "Watch out for", value: "Bolts after squirrels" }),
        /* @__PURE__ */ s.jsx(Hn, { icon: "heart", label: "Loves", value: "Belly rubs and tennis balls" })
      ] }),
      /* @__PURE__ */ s.jsx("div", { className: "mt-pill", children: "3 of 4" })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { ...oe(3, "var(--red)"), children: [
      /* @__PURE__ */ s.jsxs("div", { className: "mt-band", children: [
        /* @__PURE__ */ s.jsx("span", { className: "mt-title", children: "If something’s wrong" }),
        /* @__PURE__ */ s.jsx(Ve, { name: "siren-fill", className: "mt-mark" })
      ] }),
      /* @__PURE__ */ s.jsxs("div", { className: "mt-body mt-list", children: [
        /* @__PURE__ */ s.jsx(Hn, { icon: "cross-box", label: "Vet", value: "Elm Street Vets" }),
        /* @__PURE__ */ s.jsx(Hn, { icon: "phone", label: "Vet phone", value: "(555) 201-3344" }),
        /* @__PURE__ */ s.jsx(Hn, { icon: "shield-check", label: "Vet visits", value: "Okay to treat Max" }),
        /* @__PURE__ */ s.jsx(Hn, { icon: "siren-fill", label: "After hours", value: "City Animal ER, open 24/7" })
      ] }),
      /* @__PURE__ */ s.jsx("div", { className: "mt-pill", children: "4 of 4" })
    ] })
  ] });
}
const Oi = ["breakfast 7:30 ~ 1 cup", "walk before 9, he whines!", "pill w/ dinner (6pm!)", "potty before bed, ~10", "2 treats a day, max", "NO grapes / choc!!"], kc = [
  { icon: "bowl", title: "Breakfast", detail: "7:30 AM, 1 cup" },
  { icon: "walk", title: "Morning walk", detail: "Before 9:00 AM" },
  { icon: "pill", title: "Medication", detail: "6:00 PM, with food" },
  { icon: "tree", title: "Bedtime potty", detail: "10:00 PM" },
  { icon: "bone", title: "Treats", detail: "2 a day" },
  { no: !0, title: "Must not eat", detail: "Grapes, chocolate" }
], Y0 = Oi.slice(2), Oc = 2400, X0 = (o) => async (c) => {
  const u = o === 4 ? Oc : 520 + 440 * (o - 1) + 400;
  await c.wait(600), c.mark("scan"), c.put({ scanning: !0 });
  for (let x = 1; x <= o; x++)
    await c.wait(x === 1 ? 520 : 440), c.put({ line: x });
  await c.wait(u - 520 - 440 * (o - 1)), await c.set({ scanning: !1 }), await c.wait(1600);
};
function G0({ width: o = 480, height: c = 342 }) {
  const u = o < 476, x = o >= 640, S = x ? Oi.length : u && c < 320 ? 2 : u ? 3 : Y0.length, w = x ? Oi : Oi.slice(2, 2 + S), T = x ? kc : kc.slice(2, 2 + S), H = S === 4 ? Oc : 520 + 440 * (S - 1) + 400, A = P.useMemo(() => X0(S), [S]);
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { line: 0, scanning: !1 },
      poster: { line: S, scanning: !1 },
      play: "once",
      script: A,
      className: `mw-scan${u ? " is-narrow" : ""}${S === 2 ? " is-short" : ""}${x ? " is-wide" : ""}`,
      children: (I) => /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
        /* @__PURE__ */ s.jsxs("div", { className: "sc-note", children: [
          /* @__PURE__ */ s.jsx("div", { className: "sc-laser", "data-on": I.scanning || void 0, style: { animationDuration: `${H}ms`, "--sweep": `${S * 30 + 30}px` } }),
          w.map((V, ee) => /* @__PURE__ */ s.jsx("p", { "data-read": I.line > ee || void 0, children: V }, ee))
        ] }),
        /* @__PURE__ */ s.jsx("div", { className: "sc-cards", children: T.map((V, ee) => /* @__PURE__ */ s.jsxs("div", { className: "sc-card", "data-in": I.line > ee || void 0, children: [
          /* @__PURE__ */ s.jsx("span", { className: `sc-tile${V.no ? " sc-tile--no" : ""}`, children: V.no ? /* @__PURE__ */ s.jsx(Ve, { name: "cross-circle" }) : /* @__PURE__ */ s.jsx(Dr, { name: V.icon }) }),
          /* @__PURE__ */ s.jsxs("div", { className: "sc-text", children: [
            /* @__PURE__ */ s.jsx("b", { children: V.title }),
            /* @__PURE__ */ s.jsx("small", { children: V.detail })
          ] })
        ] }, V.title)) })
      ] })
    }
  );
}
const Sc = {
  cat: { plural: "cats", icon: "bowl", task: "Breakfast", time: "7:30 AM" },
  rabbit: { plural: "rabbits", icon: "leaf", task: "Fresh greens", time: "8:30 AM" },
  dog: { plural: "dogs", icon: "walk", task: "Morning walk", time: "7:00 AM" },
  // Only tapped by visitors, after the show.
  bird: { plural: "birds", icon: "drop", task: "Fresh water", time: "8:00 AM" },
  fish: { plural: "fish", icon: "bowl", task: "Feed flakes", time: "8:00 AM" },
  tortoise: { plural: "tortoises", icon: "carrot", task: "Veggies", time: "9:00 AM" },
  hamster: { plural: "hamsters", icon: "bowl", task: "Top up food", time: "7:00 PM" },
  lizard: { plural: "lizards", icon: "drop", task: "Mist the tank", time: "8:00 AM" }
};
async function Z0(o) {
  await o.wait(700), o.mark("pick"), await o.click("cat"), await o.set({ pet: "cat" }), await o.wait(320), await o.set({ routine: !0 }), await o.wait(1100), await o.click("rabbit"), await o.set({ pet: "rabbit" }), await o.wait(1100), await o.click("dog"), await o.set({ pet: "dog" }), await o.wait(1600), await o.set({ done: !0 });
}
const q0 = [
  ["dog", "Dog"],
  ["cat", "Cat"],
  ["rabbit", "Rabbit"],
  ["bird", "Bird"],
  ["fish", "Fish"],
  ["tortoise", "Tortoise"],
  ["hamster", "Hamster"],
  ["lizard", "Lizard"]
];
function J0({ width: o = 340, height: c = 360 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { pet: null, routine: !1, done: !1 },
      poster: { pet: "dog", routine: !0, done: !0 },
      play: "once",
      script: Z0,
      cursor: { at: { x: o - 40, y: c - 30 }, style: "touch" },
      className: "mw-profile",
      children: (u) => /* @__PURE__ */ s.jsx(b0, { s: u })
    }
  );
}
function b0({ s: o }) {
  const [c, u] = jl({ pet: o.pet, routine: o.routine }), x = Sc[c.pet ?? "cat"], [S, w] = P.useState(null), T = P.useRef(0), H = (I) => {
    T.current = performance.now(), w(I);
  }, A = () => {
    setTimeout(() => w(null), Math.max(0, 120 - (performance.now() - T.current)));
  };
  return /* @__PURE__ */ s.jsxs(s.Fragment, { children: [
    /* @__PURE__ */ s.jsx("div", { className: "pf-grid", "data-live": o.done || void 0, children: q0.map(([I, V]) => /* @__PURE__ */ s.jsxs(
      "span",
      {
        className: "pf-pet",
        "data-on": c.pet === I || void 0,
        "data-down": S === I || void 0,
        onPointerDown: o.done ? () => H(I) : void 0,
        onPointerUp: o.done ? A : void 0,
        onPointerLeave: o.done && S === I ? A : void 0,
        "data-target": ["cat", "rabbit", "dog"].includes(I) ? I : void 0,
        onClick: o.done ? () => u(() => ({ pet: I, routine: !0 })) : void 0,
        children: [
          /* @__PURE__ */ s.jsx("span", { className: "pf-tile-pet", children: /* @__PURE__ */ s.jsx(Ve, { name: I, className: "pf-glyph" }) }),
          /* @__PURE__ */ s.jsx("span", { className: "pf-name", children: V })
        ]
      },
      I
    )) }),
    /* @__PURE__ */ s.jsxs("div", { className: "pf-routine", "data-in": c.routine || void 0, children: [
      /* @__PURE__ */ s.jsxs("div", { className: "pf-head", children: [
        /* @__PURE__ */ s.jsx(Ve, { name: "clipboard", className: "pf-spark" }),
        /* @__PURE__ */ s.jsx(ir, { children: `Starter routine for ${x.plural}` })
      ] }),
      /* @__PURE__ */ s.jsxs("div", { className: "pf-row", children: [
        /* @__PURE__ */ s.jsx("span", { className: "pf-tile pf-tile--swap", children: [...new Set(Object.values(Sc).map((I) => I.icon))].map((I) => /* @__PURE__ */ s.jsx("span", { className: "pf-swap", "data-on": I === x.icon || void 0, children: /* @__PURE__ */ s.jsx(Dr, { name: I }) }, I)) }),
        /* @__PURE__ */ s.jsx("b", { children: /* @__PURE__ */ s.jsx(ir, { children: x.task }) }),
        /* @__PURE__ */ s.jsx("span", { children: /* @__PURE__ */ s.jsx(ir, { children: x.time }) })
      ] }),
      /* @__PURE__ */ s.jsxs("div", { className: "pf-row pf-row--filler", children: [
        /* @__PURE__ */ s.jsx("span", { className: "pf-tile" }),
        /* @__PURE__ */ s.jsx(nt, { w: 96, h: 8, r: 4 }),
        /* @__PURE__ */ s.jsx(nt, { w: 52, h: 8, r: 4, style: { marginLeft: "auto" } })
      ] })
    ] })
  ] });
}
async function e1(o) {
  await o.wait(700), o.mark("invite"), await o.click("invite"), await o.set({ jo: !0 }), await o.wait(1100), await o.set({ joined: !0 }), await o.wait(1600);
}
function Eo({ initial: o, color: c, name: u, role: x, children: S, className: w, ...T }) {
  return /* @__PURE__ */ s.jsxs("div", { className: `iv-person${w ? ` ${w}` : ""}`, ...T, children: [
    /* @__PURE__ */ s.jsx("span", { className: "iv-initial", style: { background: c }, children: o }),
    /* @__PURE__ */ s.jsxs("div", { className: "iv-who", children: [
      /* @__PURE__ */ s.jsx("div", { className: "iv-name", children: u }),
      /* @__PURE__ */ s.jsx("div", { className: "iv-role", children: x })
    ] }),
    S
  ] });
}
function t1({ width: o = 340, height: c = 360 }) {
  return /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { jo: !1, joined: !1 },
      poster: { jo: !0, joined: !0 },
      play: "once",
      script: e1,
      cursor: { at: { x: o - 40, y: c - 30 }, style: "touch" },
      className: "mw-invite",
      children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "iv-card", children: [
        /* @__PURE__ */ s.jsxs("div", { className: "iv-head", children: [
          /* @__PURE__ */ s.jsx("b", { children: "Care team" }),
          /* @__PURE__ */ s.jsxs("span", { className: "iv-invite", "data-target": "invite", children: [
            /* @__PURE__ */ s.jsx(Ve, { name: "person-plus", className: "iv-plus" }),
            "Invite"
          ] })
        ] }),
        /* @__PURE__ */ s.jsx(Eo, { initial: "S", color: "var(--purple)", name: "Sam", role: "Owner" }),
        /* @__PURE__ */ s.jsx(Eo, { initial: "A", color: "var(--teal)", name: "Alex", role: "Sitter, Dec 12 to 15", children: /* @__PURE__ */ s.jsx("span", { className: "iv-badge", "data-green": !0, children: "Joined" }) }),
        /* @__PURE__ */ s.jsx(Eo, { initial: "J", color: "var(--pink)", name: "Jo", role: "Neighbor", className: "iv-person--new", "data-in": u.jo || void 0, children: /* @__PURE__ */ s.jsx("span", { className: "iv-badge", "data-green": u.joined || void 0, children: /* @__PURE__ */ s.jsx(ir, { children: u.joined ? "Joined" : "Invited" }) }) }),
        /* @__PURE__ */ s.jsxs("div", { className: "iv-person iv-filler", children: [
          /* @__PURE__ */ s.jsx("span", { className: "iv-initial" }),
          /* @__PURE__ */ s.jsxs("div", { className: "iv-bars", children: [
            /* @__PURE__ */ s.jsx(nt, { w: 72, h: 8, r: 4 }),
            /* @__PURE__ */ s.jsx(nt, { w: 110, h: 8, r: 4 })
          ] })
        ] })
      ] })
    }
  );
}
async function n1(o) {
  await o.wait(1e3), o.mark("arrive"), await o.set({ arrived: !0 }), await o.wait(1800);
}
function jc({ icon: o, initial: c, color: u, title: x, ago: S, body: w, dot: T, rowRef: H, fresh: A }) {
  return /* @__PURE__ */ s.jsxs("div", { ref: H, className: `up-row${A !== void 0 ? " up-new" : ""}`, "data-in": A || void 0, children: [
    /* @__PURE__ */ s.jsx("span", { className: "up-icon", children: /* @__PURE__ */ s.jsx(Dr, { name: o }) }),
    /* @__PURE__ */ s.jsxs("div", { className: "up-main", children: [
      /* @__PURE__ */ s.jsx("span", { className: "up-initial", style: { background: u }, children: c }),
      /* @__PURE__ */ s.jsxs("div", { className: "up-line", children: [
        /* @__PURE__ */ s.jsxs("div", { children: [
          /* @__PURE__ */ s.jsx("b", { children: x }),
          " ",
          /* @__PURE__ */ s.jsx("span", { className: "up-ago", children: S }),
          w && /* @__PURE__ */ s.jsx("span", { className: "up-body", children: w })
        ] }),
        T && /* @__PURE__ */ s.jsx("span", { className: "up-dot" })
      ] })
    ] })
  ] });
}
function r1({ width: o = 340, height: c = 360 }) {
  const u = P.useRef(null), [x, S] = P.useState(0);
  return P.useLayoutEffect(() => {
    const w = u.current;
    if (!w) return;
    S(w.offsetHeight);
    const T = new ResizeObserver(() => S(w.offsetHeight));
    return T.observe(w), () => T.disconnect();
  }, []), /* @__PURE__ */ s.jsx(
    Ft,
    {
      width: o,
      height: c,
      initial: { arrived: !1 },
      poster: { arrived: !0 },
      play: "once",
      script: n1,
      cursor: { at: { x: o - 40, y: c - 30 }, style: "touch" },
      className: "mw-updates",
      children: (w) => /* @__PURE__ */ s.jsxs("div", { className: "up-sheet", children: [
        /* @__PURE__ */ s.jsxs("div", { className: "up-bar", children: [
          /* @__PURE__ */ s.jsx("b", { children: "Updates" }),
          /* @__PURE__ */ s.jsx("span", { className: "up-close", children: /* @__PURE__ */ s.jsx(Ve, { name: "cross" }) })
        ] }),
        /* @__PURE__ */ s.jsxs("div", { className: "up-list", children: [
          /* @__PURE__ */ s.jsx(jc, { rowRef: u, fresh: w.arrived, icon: "comb", initial: "J", color: "var(--pink)", title: "Jo did Brushing", ago: "now", dot: !0 }),
          /* @__PURE__ */ s.jsxs("div", { className: "up-track", style: { transform: w.arrived ? `translateY(${x}px)` : "none" }, children: [
            /* @__PURE__ */ s.jsx(jc, { icon: "paper-plane", initial: "A", color: "var(--teal)", title: "Alex posted an update", ago: "2m", body: "Napping in the sun after the park.", dot: !0 }),
            [0, 1, 2].map((T) => /* @__PURE__ */ s.jsxs("div", { className: "up-row up-row--filler", children: [
              /* @__PURE__ */ s.jsx("span", { className: "up-icon" }),
              /* @__PURE__ */ s.jsxs("div", { className: "up-main", children: [
                /* @__PURE__ */ s.jsx("span", { className: "up-initial" }),
                /* @__PURE__ */ s.jsxs("div", { className: "up-bars", children: [
                  /* @__PURE__ */ s.jsx(nt, { w: 120, h: 8, r: 4 }),
                  /* @__PURE__ */ s.jsx(nt, { w: 84, h: 8, r: 4 })
                ] })
              ] })
            ] }, T))
          ] })
        ] })
      ] })
    }
  );
}
async function l1(o) {
  await o.wait(600), o.mark("fill"), await o.set({ filled: !0 }), await o.wait(1600);
}
const i1 = [["W", 10], ["T", 11], ["F", 12], ["S", 13], ["S", 14], ["M", 15], ["T", 16]], _o = 2, Nc = 5;
function s1({ width: o = 340, height: c = 210 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: o, height: c, initial: { filled: !1 }, poster: { filled: !0 }, play: "once", script: l1, className: "mw-access", children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "ac-card", children: [
    /* @__PURE__ */ s.jsxs("div", { className: "ac-who", children: [
      /* @__PURE__ */ s.jsx("span", { className: "ac-initial", children: "A" }),
      /* @__PURE__ */ s.jsx("b", { children: "Alex" }),
      /* @__PURE__ */ s.jsx("span", { children: "Sitter" })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { className: "ac-strip", style: { "--first": _o, "--span": Nc - _o + 1 }, children: [
      /* @__PURE__ */ s.jsx("span", { className: "ac-range", "data-on": u.filled || void 0 }),
      i1.map(([x, S], w) => /* @__PURE__ */ s.jsxs("span", { className: "ac-day", "data-in": w >= _o && w <= Nc || void 0, "data-on": u.filled || void 0, children: [
        /* @__PURE__ */ s.jsx("small", { children: x }),
        /* @__PURE__ */ s.jsx("b", { children: S })
      ] }, S))
    ] }),
    /* @__PURE__ */ s.jsxs("span", { className: "ac-chip", "data-on": u.filled || void 0, children: [
      /* @__PURE__ */ s.jsx(Ve, { name: "calendar-clock" }),
      "Access ends Dec 15"
    ] }),
    /* @__PURE__ */ s.jsxs("div", { className: "ac-filler", children: [
      /* @__PURE__ */ s.jsx(nt, { w: 140, h: 8, r: 4 }),
      /* @__PURE__ */ s.jsx(nt, { w: 90, h: 8, r: 4 })
    ] })
  ] }) });
}
function Mo({ on: o, className: c, ...u }) {
  return /* @__PURE__ */ s.jsx("span", { ...u, className: `ss-toggle${c ? ` ${c}` : ""}`, "data-on": o || void 0, role: "switch", "aria-checked": o, children: /* @__PURE__ */ s.jsx("span", { className: "ss-toggle__knob" }) });
}
async function o1(o) {
  await o.wait(700), o.mark("allow"), await o.click("alex"), await o.set({ alex: !0 }), await o.wait(1500), await o.set({ done: !0 });
}
function Ro({ initial: o, color: c, name: u, children: x }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "co-person", children: [
    /* @__PURE__ */ s.jsx("span", { className: "co-initial", style: { background: c }, children: o }),
    /* @__PURE__ */ s.jsx("b", { children: u }),
    x
  ] });
}
function a1({ width: o = 340, height: c = 210 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: o, height: c, initial: { alex: !1, done: !1 }, poster: { alex: !0, done: !0 }, play: "once", script: o1, cursor: { at: { x: o - 40, y: c - 20 }, style: "touch" }, className: "mw-codes", children: (u) => /* @__PURE__ */ s.jsx(u1, { s: u }) });
}
function u1({ s: o }) {
  const [c, u] = jl({ sam: !0, alex: o.alex, jo: !1, shown: !1 }), x = (S) => o.done ? () => u((w) => ({ ...w, [S]: !w[S] })) : void 0;
  return /* @__PURE__ */ s.jsxs("div", { className: "co-card", "data-live": o.done || void 0, children: [
    /* @__PURE__ */ s.jsxs("div", { className: "co-code", children: [
      /* @__PURE__ */ s.jsx(Ve, { name: "lock", className: "co-lock" }),
      /* @__PURE__ */ s.jsx("b", { children: "Door code" }),
      /* @__PURE__ */ s.jsx("span", { className: "co-dots", onClick: x("shown"), children: c.shown ? "1934" : "••••" })
    ] }),
    /* @__PURE__ */ s.jsx(Ro, { initial: "S", color: "var(--purple)", name: "Sam", children: /* @__PURE__ */ s.jsx(Mo, { on: c.sam, className: "co-toggle", onClick: x("sam") }) }),
    /* @__PURE__ */ s.jsx(Ro, { initial: "A", color: "var(--teal)", name: "Alex", children: /* @__PURE__ */ s.jsx(Mo, { on: c.alex, className: "co-toggle", "data-target": "alex", onClick: x("alex") }) }),
    /* @__PURE__ */ s.jsx(Ro, { initial: "J", color: "var(--pink)", name: "Jo", children: /* @__PURE__ */ s.jsx(Mo, { on: c.jo, className: "co-toggle", onClick: x("jo") }) }),
    /* @__PURE__ */ s.jsxs("div", { className: "co-person co-filler", children: [
      /* @__PURE__ */ s.jsx("span", { className: "co-initial" }),
      /* @__PURE__ */ s.jsx(nt, { w: 80, h: 8, r: 4 })
    ] })
  ] });
}
async function c1(o) {
  await o.wait(700), o.mark("call"), await o.click("call"), await o.set({ calling: !0 }), await o.wait(1600), await o.set({ done: !0 });
}
const d1 = "M8.6 2.625C9.665 2.625 10.375 3.158 10.73 4.223L11.735 7.439C12.071 8.446 11.808 9.294 10.947 9.983L10.101 10.648C10.868 12.049 11.951 13.132 13.352 13.899L14.012 13.059C14.704 12.194 15.559 11.931 16.577 12.27L19.761 13.265C20.837 13.623 21.375 14.335 21.375 15.4L21.375 16.5C21.375 17.842 20.898 18.99 19.944 19.944C18.99 20.898 17.842 21.375 16.5 21.375C12.658 21.375 9.385 20.023 6.681 17.319C3.977 14.615 2.625 11.342 2.625 7.5C2.625 6.158 3.102 5.01 4.056 4.056C5.01 3.102 6.158 2.625 7.5 2.625Z";
function f1() {
  const o = (c) => `M14.4 ${9.6 - c}A${c} ${c} 0 0 1 ${14.4 + c} 9.6`;
  return /* @__PURE__ */ s.jsxs("svg", { className: "so-ring", viewBox: "0 0 24 24", "aria-hidden": !0, children: [
    /* @__PURE__ */ s.jsx("path", { d: d1, fill: "currentColor", transform: "translate(-1.6 1.6) scale(0.92)" }),
    [2.6, 5, 7.4].map((c, u) => /* @__PURE__ */ s.jsx("path", { className: "so-wave", d: o(c), style: { animationDelay: `${u * 180}ms` } }, c))
  ] });
}
function Po({ tile: o, name: c, sub: u, call: x, calling: S, onCall: w }) {
  return /* @__PURE__ */ s.jsxs("div", { className: "so-row", children: [
    o,
    /* @__PURE__ */ s.jsxs("div", { className: "so-text", children: [
      /* @__PURE__ */ s.jsx("b", { children: c }),
      /* @__PURE__ */ s.jsx("span", { children: u })
    ] }),
    /* @__PURE__ */ s.jsx("span", { className: "so-call", "data-target": x ? "call" : void 0, "data-on": S || void 0, onClick: w, children: S ? /* @__PURE__ */ s.jsx(f1, {}) : /* @__PURE__ */ s.jsx(Ve, { name: "phone" }) })
  ] });
}
function p1({ width: o = 370, height: c = 256 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: o, height: c, initial: { calling: !1, done: !1 }, poster: { calling: !0, done: !0 }, play: "once", script: c1, cursor: { at: { x: o - 60, y: c - 20 }, style: "touch" }, className: "mw-sos", children: (u) => /* @__PURE__ */ s.jsx(h1, { s: u }) });
}
function h1({ s: o }) {
  const [c, u] = jl(o.calling);
  return /* @__PURE__ */ s.jsxs("div", { className: "so-list", "data-live": o.done || void 0, children: [
    /* @__PURE__ */ s.jsx(Po, { tile: /* @__PURE__ */ s.jsx("span", { className: "so-tile so-tile--red", children: /* @__PURE__ */ s.jsx(Ve, { name: "cross-box" }) }), name: "Elm Street Vets", sub: "Okay to treat Milo" }),
    /* @__PURE__ */ s.jsx(Po, { tile: /* @__PURE__ */ s.jsx("span", { className: "so-tile so-initial", style: { background: "var(--purple)" }, children: "S" }), name: "Sam Rivera", sub: "(555) 010-4821" }),
    /* @__PURE__ */ s.jsx(
      Po,
      {
        tile: /* @__PURE__ */ s.jsx("span", { className: "so-tile so-tile--red", children: /* @__PURE__ */ s.jsx(Ve, { name: "siren-fill" }) }),
        name: "City Animal ER",
        sub: /* @__PURE__ */ s.jsx(ir, { children: c ? "Calling…" : "24/7 · (555) 010-9900" }),
        call: !0,
        calling: c,
        onCall: o.done ? () => u((x) => !x) : void 0
      }
    ),
    /* @__PURE__ */ s.jsxs("div", { className: "so-row so-filler", children: [
      /* @__PURE__ */ s.jsx("span", { className: "so-tile" }),
      /* @__PURE__ */ s.jsxs("div", { className: "so-bars", children: [
        /* @__PURE__ */ s.jsx(nt, { w: 110, h: 8, r: 4 }),
        /* @__PURE__ */ s.jsx(nt, { w: 72, h: 8, r: 4 })
      ] })
    ] }),
    /* @__PURE__ */ s.jsxs("div", { className: "so-row so-filler", children: [
      /* @__PURE__ */ s.jsx("span", { className: "so-tile" }),
      /* @__PURE__ */ s.jsxs("div", { className: "so-bars", children: [
        /* @__PURE__ */ s.jsx(nt, { w: 92, h: 8, r: 4 }),
        /* @__PURE__ */ s.jsx(nt, { w: 124, h: 8, r: 4 })
      ] })
    ] })
  ] });
}
async function m1(o) {
  await o.wait(700), o.mark("read"), await o.set({ read: !0 }), await o.wait(1500);
}
function v1({ width: o = 340, height: c = 210 }) {
  return /* @__PURE__ */ s.jsx(Ft, { width: o, height: c, initial: { read: !1 }, poster: { read: !0 }, play: "once", script: m1, className: "mw-device", children: (u) => /* @__PURE__ */ s.jsxs("div", { className: "dv-note", children: [
    /* @__PURE__ */ s.jsxs("span", { className: "dv-badge", "data-on": u.read || void 0, children: [
      /* @__PURE__ */ s.jsx(Ve, { name: "shield-check" }),
      "Read on this phone"
    ] }),
    /* @__PURE__ */ s.jsx("p", { children: "Milo ~ 1 scoop am & pm" }),
    /* @__PURE__ */ s.jsx("p", { children: "walk before 9, he whines!" }),
    /* @__PURE__ */ s.jsx("p", { children: "spare key w/ Jo next door" })
  ] }) });
}
const y1 = {
  "claim-demo": _0,
  "gettingin-demo": L0,
  "home-demo": U0,
  "meet-demo": Q0,
  "scan-demo": G0,
  "profile-demo": J0,
  "invite-demo": t1,
  "updates-demo": r1,
  "access-demo": s1,
  "codes-demo": a1,
  "sos-demo": p1,
  "device-demo": v1
}, Cc = (o) => ({ width: Math.round(o.clientWidth) || 360, height: Math.round(o.clientHeight) || 342 });
function g1({ el: o, Demo: c }) {
  const [u, x] = P.useState(() => Cc(o));
  return P.useEffect(() => {
    const S = new ResizeObserver(() => x(Cc(o)));
    return S.observe(o), () => S.disconnect();
  }, [o]), /* @__PURE__ */ s.jsx(c, { width: u.width, height: u.height });
}
const w1 = Promise.all(["450 16px Allo", "600 24px Caveat"].map((o) => document.fonts.load(o))).catch(() => {
});
Promise.race([w1, new Promise((o) => setTimeout(o, 1500))]).then(() => {
  for (const [o, c] of Object.entries(y1)) {
    const u = document.getElementById(o);
    u && zf.createRoot(u).render(/* @__PURE__ */ s.jsx(g1, { el: u, Demo: c }));
  }
});
